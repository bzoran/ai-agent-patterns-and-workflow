# EXAMPLE-001: Add user profile avatar upload

## Status: PLANNING

## Summary

- Add avatar upload endpoint with image validation and resizing
- Integrate with existing object storage service
- Update user profile API to return avatar URL

## Branch

`feature/EXAMPLE-001-avatar-upload` (from `main`)

## Implementation Plan

1. Add upload endpoint in `src/routes/users.ts`
   - POST /users/:id/avatar
   - Validate content type (JPEG, PNG, WebP) and file size (5MB)
2. Create image processing utility in `src/lib/image.ts`
   - Resize to 256x256, crop to square
   - Use sharp library
3. Integrate with storage client in `src/lib/storage.ts`
   - Upload resized image
   - Delete old avatar if exists
4. Update user model to persist avatar URL
5. Add tests for upload endpoint and image processing

## Files to Modify

- `src/routes/users.ts` - add upload endpoint
- `src/lib/image.ts` - new file for image processing
- `src/models/user.ts` - ensure avatarUrl field is handled
- `tests/routes/users.test.ts` - upload endpoint tests
- `tests/lib/image.test.ts` - image processing tests

## Findings & Research

- `sharp` is already in package.json (used by another feature)
- Storage client supports `upload(key, buffer)` and `delete(key)` methods
- Existing upload pattern in `src/routes/documents.ts` can be referenced

## Questions

- Should we generate multiple sizes (thumbnail + full) or just one?
- What should the storage key format be? Suggest: `avatars/{userId}/{timestamp}.webp`
- Do we need to handle animated GIFs (would require different processing)?
