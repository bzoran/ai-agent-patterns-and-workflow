# EXAMPLE-001: Add user profile avatar upload

## Description

Users should be able to upload a profile avatar image. The image should be resized to 256x256, stored in the configured object storage, and displayed on the user's profile page. Supported formats: JPEG, PNG, WebP.

## Acceptance Criteria

- [ ] Upload endpoint accepts JPEG, PNG, and WebP images up to 5MB
- [ ] Images are resized to 256x256 maintaining aspect ratio (crop to square)
- [ ] Uploaded avatars are stored in object storage (S3/GCS/local, configurable)
- [ ] Profile API returns the avatar URL
- [ ] Default placeholder avatar when no custom avatar exists
- [ ] Old avatar is deleted when a new one is uploaded

## Linked Issues

- EXAMPLE-002: User profile page redesign - In Progress (depends on)
- EXAMPLE-003: Object storage service setup - Done (prerequisite)

## Comments

> "Let's use sharp for image processing - it's fast and handles all our formats."
> - Tech Lead, March 1

> "Make sure we validate the content type server-side, not just the extension."
> - Security review note

## Additional Context

- The object storage service (EXAMPLE-003) is already deployed and has a client library at `src/lib/storage.ts`
- Current user model has an `avatarUrl` field that's nullable
- Max file size is enforced at the reverse proxy level (nginx) but should also be checked in the API
