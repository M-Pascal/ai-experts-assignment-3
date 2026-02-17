# Bug Fixation Explanation

## What was the bug?

When `oauth2_token` was a dictionary (e.g., `{"access_token": "stale", "expires_at": 0}`) with an expired timestamp, the `request()` method would detect the expiration and call `refresh_oauth2()` to get a fresh token, but it would **not** set the `Authorization` header in the outgoing request.

## Why did it happen?

The code correctly handled token refresh for both `OAuth2Token` objects and dictionaries in the expiration check, but after calling `refresh_oauth2()`, it failed to set the Authorization header for the newly refreshed token.

The original implementation likely missed the check that sets the Authorization header after refresh:

```python
if isinstance(self.oauth2_token, OAuth2Token):
    headers["Authorization"] = self.oauth2_token.as_header()
```

This means that even though the token was refreshed to a valid `OAuth2Token` object, the header was never applied to the actual HTTP request.

## Why does your fix actually solve it?

The fix ensures that after any token refresh (triggered by expiration detection), the code checks if `oauth2_token` is now an `OAuth2Token` instance and sets the Authorization header accordingly.

The flow now works correctly:

1. Detect expired dict token
2. Call `refresh_oauth2()` which converts it to a fresh `OAuth2Token`
3. Set the Authorization header using the new token

Since `refresh_oauth2()` always creates an `OAuth2Token` object, the isinstance check will pass, and the header will be set.

## What's one realistic case / edge case your tests still don't cover?

**Race condition with concurrent token refresh attempts**: If multiple threads call `request()` with an expired token simultaneously, they could all trigger `refresh_oauth2()` at the same time, potentially causing multiple refresh requests to the OAuth provider. This could lead to rate limiting or unnecessary API calls.

Additionally, the tests don't cover the scenario where `expires_at` in a dict is set to a future timestamp (valid token as dict) - the code would refresh it unnecessarily since only sets headers for `OAuth2Token` instances, not dicts. A valid dict token would be refreshed but then properly used after conversion.
