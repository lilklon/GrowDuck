# /UnrealEngine.com/WebAPI - Web API Module

**Import:** `using { /UnrealEngine.com/WebAPI }`

This module provides HTTP client functionality for licensed developers to make web requests through configured backend services.

## Classes

### `client_id`
Base class for creating private client identifiers. Licensed users derive versions of this class within their modules to establish configuration keys mapping to backend endpoints.

**IMPORTANT:** Do not make your derived `client_id` class public. This object type is your private key to your backend.

```verse
my_client_id := class(client_id):
    # Your private client ID
```

### `client`
HTTP client instance used to execute web requests against configured endpoints.

### `response`
HTTP response data including status codes and headers.

### `body_response`
Specialized response containing HTTP metadata and response body content.

---

## Functions

### `MakeClient(ClientId:client_id):client`
Creates an HTTP client instance from a derived `client_id` class. Initializes communication with the backend service mapped to your client identifier.

```verse
MyClient := MakeClient(my_client_id{})
```
