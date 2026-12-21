import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteObject, getBytes, ref, uploadBytes } from 'firebase/storage';
import { testEnvironment } from './helpers.mjs';

let env;
before(async () => (env = await testEnvironment()));
after(() => env.cleanup());
beforeEach(() => env.clearStorage());

const ana = () => env.authenticatedContext('ana').storage();
const ben = () => env.authenticatedContext('ben').storage();
const nobody = () => env.unauthenticatedContext().storage();

const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
const asJpeg = { contentType: 'image/jpeg' };
const path = 'users/ana/photos/photo-1.jpg';

describe('photos', () => {
  test('you can upload, read and delete your photos', async () => {
    await assertSucceeds(uploadBytes(ref(ana(), path), jpeg, asJpeg));
    await assertSucceeds(getBytes(ref(ana(), path)));
    await assertSucceeds(deleteObject(ref(ana(), path)));
  });

  for (const [who, storage] of [
    ['another user', ben],
    ['someone signed out', nobody],
  ]) {
    test(`${who} can't read, upload or delete them`, async () => {
      await env.withSecurityRulesDisabled((ctx) =>
        uploadBytes(ref(ctx.storage(), path), jpeg, asJpeg),
      );
      await assertFails(getBytes(ref(storage(), path)));
      await assertFails(deleteObject(ref(storage(), path)));
      await assertFails(uploadBytes(ref(storage(), 'users/ana/photos/photo-2.jpg'), jpeg, asJpeg));
    });
  }

  test('files that are not images are refused', () =>
    assertFails(uploadBytes(ref(ana(), path), jpeg, { contentType: 'application/pdf' })));

  test('photos of 10 MB or more are refused', () =>
    assertFails(uploadBytes(ref(ana(), path), new Uint8Array(10 * 1024 * 1024), asJpeg)));

  test('photos just under 10 MB are fine', () =>
    assertSucceeds(uploadBytes(ref(ana(), path), new Uint8Array(10 * 1024 * 1024 - 1), asJpeg)));

  test('only photos/{id}.jpg can be uploaded', async () => {
    await assertFails(uploadBytes(ref(ana(), 'users/ana/photos/photo-1.png'), jpeg, asJpeg));
    await assertFails(uploadBytes(ref(ana(), 'users/ana/backup.jpg'), jpeg, asJpeg));
    await assertFails(uploadBytes(ref(ana(), 'public/photo-1.jpg'), jpeg, asJpeg));
  });
});
