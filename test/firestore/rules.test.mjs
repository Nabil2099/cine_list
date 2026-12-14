import {after, before, test} from 'node:test';
import {readFileSync} from 'node:fs';
import {initializeTestEnvironment, assertFails as deny, assertSucceeds as allow} from '@firebase/rules-unit-testing';
import {doc, getDoc, setDoc, updateDoc, deleteDoc, serverTimestamp, setLogLevel} from 'firebase/firestore';

let env, alice, bob;
setLogLevel('error');
const review = {
  movieId: 42, movieTitle: 'Example', uid:'alice', authorName:'Alice',
  authorAvatarKey:'cinema', rating:4, comment:'Great pacing', createdAt:serverTimestamp(),
  likedBy:[], dislikedBy:[], mediaType:'movie'
};
before(async () => {
  env=await initializeTestEnvironment({projectId:'demo-cinelist',firestore:{rules:readFileSync('../../firestore.rules','utf8')}});
  alice=env.authenticatedContext('alice').firestore();
  bob=env.authenticatedContext('bob').firestore();
  await env.withSecurityRulesDisabled(async ctx=>{
    const db=ctx.firestore();
    await setDoc(doc(db,'admins/staff'),{});
    await setDoc(doc(db,'banned_users/banned'),{});
    await setDoc(doc(db,'community_challenges/week'),{participantUids:[]});
    await setDoc(doc(db,'users/alice/notifications/old'),{isRead:false});
  });
});
after(async()=>env?.cleanup());

test('only authors edit reviews and only the caller can react',async()=>{
  const own=doc(alice,'reviews/42_alice'), other=doc(bob,'reviews/42_alice');
  await deny(setDoc(own,{...review,isVerifiedWatch:true}));
  await deny(setDoc(own,{...review,likedBy:['bob']}));
  await allow(setDoc(own,review));
  await allow(updateDoc(own,{rating:5}));
  await deny(updateDoc(other,{comment:'overwrite'}));
  await deny(updateDoc(other,{uid:'bob',comment:'overwrite'}));
  await deny(updateDoc(own,{movieId:44}));
  await deny(updateDoc(own,{replyCount:10}));
  await allow(updateDoc(other,{likedBy:['bob']}));
  await deny(updateDoc(other,{dislikedBy:['bob']}));
  await deny(updateDoc(own,{likedBy:[]}));
  await allow(updateDoc(other,{likedBy:[],dislikedBy:['bob']}));
  await deny(updateDoc(other,{likedBy:['alice']}));
  await deny(deleteDoc(other));
  const reply=doc(bob,'reviews/42_alice/comments/test');
  await allow(setDoc(reply,{uid:'bob',authorName:'Bob',authorAvatarKey:'cinema',text:'Hello',createdAt:serverTimestamp()}));
  await deny(deleteDoc(doc(alice,reply.path)));
  await allow(deleteDoc(reply));
  await allow(deleteDoc(doc(env.authenticatedContext('staff').firestore(),own.path)));
});
test('profiles freeze reputation and protect private preferences',async()=>{
  const profile=doc(alice,'users/alice');
  const data={displayName:'Alice',bio:'',avatarKey:'cinema',updatedAt:serverTimestamp()};
  await deny(setDoc(profile,{...data,reputation:5}));
  await deny(setDoc(profile,{...data,email:'private'}));
  await allow(setDoc(profile,data));
  await deny(updateDoc(profile,{reputation:1}));
  await deny(updateDoc(doc(bob,profile.path),{reputation:1}));
  await allow(updateDoc(profile,{bio:'Hello'}));
  await allow(setDoc(doc(alice,'users/alice/private/settings'),{theme:'dark'}));
  await deny(getDoc(doc(bob,'users/alice/private/settings')));
});
test('notifications are read-only except owner dismissal and read status',async()=>{
  const path='users/alice/notifications/old';
  await deny(setDoc(doc(bob,'users/alice/notifications/new'),{actorUid:'bob',type:'like',createdAt:serverTimestamp()}));
  await deny(getDoc(doc(bob,path)));
  await allow(updateDoc(doc(alice,path),{isRead:true}));
  await allow(deleteDoc(doc(alice,path)));
});
test('movie and TV documents coexist and are owner-only',async()=>{
  const movie={movieId:42,title:'Example',voteAverage:5,status:'watched',addedAt:serverTimestamp()};
  const path='users/alice/watchlist/';
  await allow(setDoc(doc(alice,path+'42'),movie));
  await allow(setDoc(doc(alice,path+'tv_42'),{...movie,mediaType:'tv'}));
  await deny(updateDoc(doc(alice,path+'42'),{mediaType:'tv'}));
  await deny(getDoc(doc(bob,path+'tv_42')));
  await allow(setDoc(doc(alice,'reviews/tv_42_alice'),{...review,mediaType:'tv'}));
});
test('lists, challenges and suspension enforce caller identity',async()=>{
  const path='community_lists/example';
  await allow(setDoc(doc(alice,path),{authorUid:'alice',authorName:'Alice',authorAvatarKey:'cinema',movies:[{movieId:42}],title:'Favorites',description:'',createdAt:serverTimestamp(),likedBy:[]}));
  await deny(updateDoc(doc(alice,path),{authorUid:'bob'}));
  await deny(updateDoc(doc(bob,path),{likedBy:['alice']}));
  await allow(updateDoc(doc(bob,path),{likedBy:['bob']}));
  const challenge=doc(alice,'community_challenges/week');
  await allow(updateDoc(challenge,{participantUids:['alice']}));
  await deny(updateDoc(challenge,{participantUids:['alice','bob']}));
  const banned=env.authenticatedContext('banned').firestore();
  await deny(setDoc(doc(banned,'reviews/42_banned'),{...review,uid:'banned'}));
});

test('moderation reports match the actual review and stay staff-only',async()=>{
  const reviewId='67_alice';
  await allow(setDoc(doc(alice,'reviews/'+reviewId),{...review,movieId:67}));
  const path='reports/'+reviewId+'_bob';
  const report={reviewId, reportedUid:'alice', reportedAuthorName:'Alice', movieTitle:'Example',
    reviewComment:review.comment, reporterUid:'bob', reason:'hate_speech', details:'',
    createdAt:serverTimestamp(),status:'pending'};
  await deny(setDoc(doc(bob,path),{...report,reviewComment:'fabricated'}));
  await deny(setDoc(doc(bob,path),{...report,reportedUid:'someone_else'}));
  await allow(setDoc(doc(bob,path),report));
  await deny(getDoc(doc(alice,path)));
  await allow(getDoc(doc(env.authenticatedContext('staff').firestore(),path)));
});
