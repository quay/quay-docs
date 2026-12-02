---
title: Project Quay API reference
---

{#- Project Quay upstream defaults for the DogsBay spike. -#}

# Project Quay API reference { #api-reference }

You can use the Project Quay REST API, which is based on the OAuth 2.0 protocol, to manage repositories, images, permissions, and other registry resources. This reference documents endpoints, request and response schemas, authentication requirements, and error codes.

Project Quay follows Semantic Versioning (SemVer) principles, ensuring predictable API stability across releases, such as:

- **Major releases**: Introduce new capabilities. Might include breaking changes to API compatibility. For example, the API of Project Quay *2.0* differs from Project Quay *3.0*.
- **Minor releases**: Add new functionality in a backward-compatible manner. For example, a *3.y* release adds functionality to the version *3.* release.
- **Patch releases**: Deliver bug fixes and improvements while preserving backward compatibility with minor releases, such as *3.y.z*.

The following guide describes the Project Quay API in more detail, and provides details on the following topics:

- API endpoint structure, including supported HTTP methods
- Request and response schemas for each endpoint
- Required and optional parameters
- Authentication and authorization requirements
- Common error codes and troubleshooting information

## Authorization { #authorization }

oauth2_implicit

### Scopes { #authorization-scopes }

The following scopes are used to control access to the API endpoints:

<table>
<thead>
<tr>
  <th>Scope</th>
  <th>Description</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>repo:read</strong></td>
  <td>This application will be able to view and pull all repositories visible to the granting user or robot account</td>
</tr>
<tr>
  <td><strong>repo:write</strong></td>
  <td>This application will be able to view, push and pull to all repositories to which the granting user or robot account has write access</td>
</tr>
<tr>
  <td><strong>repo:admin</strong></td>
  <td>This application will have administrator access to all repositories to which the granting user or robot account has access</td>
</tr>
<tr>
  <td><strong>repo:create</strong></td>
  <td>This application will be able to create repositories in to any namespaces that the granting user or robot account is allowed to create repositories</td>
</tr>
<tr>
  <td><strong>user:read</strong></td>
  <td>This application will be able to read user information such as username and email address.</td>
</tr>
<tr>
  <td><strong>org:admin</strong></td>
  <td>This application will be able to administer your organizations including creating robots, creating teams, adjusting team membership, and changing billing settings. You should have absolute trust in the requesting application before granting this permission.</td>
</tr>
<tr>
  <td><strong>super:user</strong></td>
  <td>This application will be able to administer your installation including managing users, managing organizations and other features found in the superuser panel. You should have absolute trust in the requesting application before granting this permission.</td>
</tr>
<tr>
  <td><strong>user:admin</strong></td>
  <td>This application will be able to administer your account including creating robots and granting them permissions to your repositories. You should have absolute trust in the requesting application before granting this permission.</td>
</tr>
</tbody>
</table>


## appspecifictokens { #appspecifictokens }

Manages app specific tokens for the current user.

### createAppToken { #createapptoken }

Create a new app specific token for user.

#### POST /api/v1/user/apptoken { #createapptoken-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Request body schema (application/json) { #createapptoken-request-body-schema }

Description of a new token.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>title</strong><br><br><em>required</em>|Friendly name to help identify the token</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createapptoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createapptoken-example-command }

```terminal
 $ curl -X POST \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "MyAppToken"
  }' \
  "http://quay-server.example.com/api/v1/user/apptoken"
```

### listAppTokens { #listapptokens }

Lists the app specific tokens for the user.

#### GET /api/v1/user/apptoken { #listapptokens-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #listapptokens-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>expiring</strong> <em>optional</em></td>
  <td>If true, only returns those tokens expiring soon</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #listapptokens-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listapptokens-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "http://quay-server.example.com/api/v1/user/apptoken"
```

### getAppToken { #getapptoken }

Returns a specific app token for the user.

#### GET /api/v1/user/apptoken/{token_uuid} { #getapptoken-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getapptoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>token_uuid</strong> <em>required</em></td>
  <td>The uuid of the app specific token</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getapptoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getapptoken-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "http://quay-server.example.com/api/v1/user/apptoken/<token_uuid>"
```

### revokeAppToken { #revokeapptoken }

Revokes a specific app token for the user.

#### DELETE /api/v1/user/apptoken/{token_uuid} { #revokeapptoken-delete }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #revokeapptoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>token_uuid</strong> <em>required</em></td>
  <td>The uuid of the app specific token</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #revokeapptoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #revokeapptoken-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <access_token>" \
  "http://quay-server.example.com/api/v1/user/apptoken/<token_uuid>"
```

## build { #build }

Create, list, cancel and get status/logs of repository builds.

### getRepoBuildStatus { #getrepobuildstatus }

Return the status for the builds specified by the build uuids.

#### GET /api/v1/repository/{repository}/build/{build_uuid}/status { #getrepobuildstatus-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepobuildstatus-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuildstatus-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### getRepoBuildLogs { #getrepobuildlogs }

Return the build logs for the build specified by the build uuid.

#### GET /api/v1/repository/{repository}/build/{build_uuid}/logs { #getrepobuildlogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepobuildlogs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuildlogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### getRepoBuild { #getrepobuild }

Returns information about a build.

#### GET /api/v1/repository/{repository}/build/{build_uuid} { #getrepobuild-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepobuild-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuild-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### cancelRepoBuild { #cancelrepobuild }

Cancels a repository build.

#### DELETE /api/v1/repository/{repository}/build/{build_uuid} { #cancelrepobuild-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #cancelrepobuild-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #cancelrepobuild-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### requestRepoBuild { #requestrepobuild }

Request that a repository be built and pushed from the specified input.

#### POST /api/v1/repository/{repository}/build/ { #requestrepobuild-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #requestrepobuild-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #requestrepobuild-request-body-schema }

Description of a new repository build.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>file_id</strong><br><br><em>optional</em>|The file id that was generated when the build spec was uploaded</td>
  <td>string</td>
  <td><strong>archive_url</strong><br><br><em>optional</em>|The URL of the .tar.gz to build. Must start with "http" or "https".</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>subdirectory</strong><br><br><em>optional</em>|Subdirectory in which the Dockerfile can be found. You can only specify this or dockerfile_path</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>dockerfile_path</strong><br><br><em>optional</em>|Path to a dockerfile. You can only specify this or subdirectory.</td>
  <td>string</td>
  <td><strong>context</strong><br><br><em>optional</em>|Pass in the context for the dockerfile. This is optional.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>pull_robot</strong><br><br><em>optional</em>|Username of a Quay robot account to use as pull credentials</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tags</strong><br><br><em>optional</em>|The tags to which the built images will be pushed. If none specified, "latest" is used.</td>
  <td>array of string <code>non-empty</code> <code>unique</code></td>
</tr>
</tbody>
</table>


#### Responses { #requestrepobuild-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### getRepoBuilds { #getrepobuilds }

Get the list of repository builds.

#### GET /api/v1/repository/{repository}/build/ { #getrepobuilds-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepobuilds-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getrepobuilds-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>since</strong> <em>optional</em></td>
  <td>Returns all builds since the given unix timecode</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>The maximum number of builds to return</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuilds-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


## discovery { #discovery }

API discovery information.

### discovery { #discovery-discovery }

List all of the API endpoints available in the swagger API format.

#### GET /api/v1/discovery { #discovery-get }

\*\*\*Authorizations: \*\*\*

#### Query parameters { #discovery-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>internal</strong> <em>optional</em></td>
  <td>Whether to include internal APIs.</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #discovery-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #discovery-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/discovery?query=true" \
    -H "Authorization: Bearer <access_token>"
```

## renewBootstrapToken { #renewbootstraptoken }

Rotate the programmatic bootstrap OAuth token.

### POST /api/v1/bootstrap/renew { #renewbootstraptoken-post }

Renew the bootstrap token and write the new token value to `BOOTSTRAP_TOKEN_PATH` or the configured Kubernetes Secret. The previous bootstrap token is invalidated immediately. The response does not include the new token value; read it from the configured storage location after renewal.

This endpoint is available only when `FEATURE_PROGRAMMATIC_BOOTSTRAP` is `true`.

**Authorizations:** Bearer token (bootstrap token)

### Request body { #renewbootstraptoken-request-body }

No request body.

### Responses { #renewbootstraptoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful renewal</td>
  <td><code>{"status": "rotated"}</code></td>
</tr>
<tr>
  <td>401</td>
  <td>Invalid, missing, or expired bootstrap token</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


!!! note

    When the bootstrap token is expired, renewal is accepted only from localhost. On Kubernetes and OpenShift Container Platform, use port forwarding and ensure the request includes the `X-Quay-Bootstrap-Renewal-Location: local` header set by the ingress layer.

### Example command { #renewbootstraptoken-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/bootstrap/renew" \
  -H "Authorization: Bearer <bootstrap_token>"
```

```json title="Example response"
{"status": "rotated"}
```

## error { #error }

Error details API.

### getErrorDescription { #geterrordescription }

Get a detailed description of the error.

#### GET /api/v1/error/{error_type} { #geterrordescription-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #geterrordescription-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>error_type</strong> <em>required</em></td>
  <td>The error code identifying the type of error.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #geterrordescription-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td>&lt;&lt;_apierrordescription,ApiErrorDescription&gt;&gt;</td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #geterrordescription-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/error/<error_type>" \
    -H "Authorization: Bearer <access_token>"
```

## globalmessages { #globalmessages }

Messages API.

### createGlobalMessage { #createglobalmessage }

Create a message.

#### POST /api/v1/messages { #createglobalmessage-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Request body schema (application/json) { #createglobalmessage-request-body-schema }

Create a new message

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>message</strong><br><br><em>required</em>|A single message</td>
  <td>object</td>
</tr>
</tbody>
</table>


#### Responses { #createglobalmessage-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createglobalmessage-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/messages" \
    -H "Authorization: Bearer <access_token>" \
    -H "Content-Type: application/json" \
    -d '{
        "message": {
            "content": "Hi",
            "media_type": "text/plain",
            "severity": "info"
        }
    }'
```

### getGlobalMessages { #getglobalmessages }

Return a super users messages.

#### GET /api/v1/messages { #getglobalmessages-get }

\*\*\*Authorizations: \*\*\*

#### Responses { #getglobalmessages-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getglobalmessages-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/messages" \
    -H "Authorization: Bearer <access_token>"
```

### deleteGlobalMessage { #deleteglobalmessage }

Delete a message.

#### DELETE /api/v1/message/{uuid} { #deleteglobalmessage-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteglobalmessage-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteglobalmessage-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteglobalmessage-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/message/<uuid>" \
    -H "Authorization: Bearer <access_token>"
```

## logs { #logs }

Access usage logs for organizations or repositories.

### getAggregateUserLogs { #getaggregateuserlogs }

Returns the aggregated logs for the current user.

#### GET /api/v1/user/aggregatelogs { #getaggregateuserlogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #getaggregateuserlogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>performer</strong> <em>optional</em></td>
  <td>Username for which to filter logs.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getaggregateuserlogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getaggregateuserlogs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "<quay-server.example.com>/api/v1/user/aggregatelogs?performer=<username>&starttime=<MM/DD/YYYY>&endtime=<MM/DD/YYYY>"
```

### exportUserLogs { #exportuserlogs }

Returns the aggregated logs for the current user.

#### POST /api/v1/user/exportlogs { #exportuserlogs-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #exportuserlogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #exportuserlogs-request-body-schema }

Configuration for an export logs operation

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>callback_url</strong><br><br><em>optional</em>|The callback URL to invoke with a link to the exported logs</td>
  <td>string</td>
  <td><strong>callback_email</strong><br><br><em>optional</em>|The e-mail address at which to e-mail a link to the exported logs</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #exportuserlogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #exportuserlogs-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
        "starttime": "<MM/DD/YYYY>",
        "endtime": "<MM/DD/YYYY>",
        "callback_email": "your.email@example.com"
      }' \
  "http://<quay-server.example.com>/api/v1/user/exportlogs"
```

### listUserLogs { #listuserlogs }

List the logs for the current user.

#### GET /api/v1/user/logs { #listuserlogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #listuserlogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>performer</strong> <em>optional</em></td>
  <td>Username for which to filter logs.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listuserlogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listuserlogs-example-command }

```terminal
$ curl -X GET   -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"   "<quay-server.example.com>/api/v1/user/logs"
```

### getAggregateOrgLogs { #getaggregateorglogs }

Gets the aggregated logs for the specified organization.

#### GET /api/v1/organization/{orgname}/aggregatelogs { #getaggregateorglogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getaggregateorglogs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getaggregateorglogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>performer</strong> <em>optional</em></td>
  <td>Username for which to filter logs.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getaggregateorglogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getaggregateorglogs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "<quay-server.example.com>/api/v1/organization/{orgname}/aggregatelogs"
```

### exportOrgLogs { #exportorglogs }

Exports the logs for the specified organization.

#### POST /api/v1/organization/{orgname}/exportlogs { #exportorglogs-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #exportorglogs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #exportorglogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #exportorglogs-request-body-schema }

Configuration for an export logs operation

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>callback_url</strong><br><br><em>optional</em>|The callback URL to invoke with a link to the exported logs</td>
  <td>string</td>
  <td><strong>callback_email</strong><br><br><em>optional</em>|The e-mail address at which to e-mail a link to the exported logs</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #exportorglogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #exportorglogs-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
        "starttime": "<MM/DD/YYYY>",
        "endtime": "<MM/DD/YYYY>",
        "callback_email": "org.logs@example.com"
      }' \
  "http://<quay-server.example.com>/api/v1/organization/{orgname}/exportlogs"
```

### listOrgLogs { #listorglogs }

List the logs for the specified organization.

#### GET /api/v1/organization/{orgname}/logs { #listorglogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #listorglogs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listorglogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>performer</strong> <em>optional</em></td>
  <td>Username for which to filter logs.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorglogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorglogs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "http://<quay-server.example.com>/api/v1/organization/{orgname}/logs"
```

### getAggregateRepoLogs { #getaggregaterepologs }

Returns the aggregated logs for the specified repository.

#### GET /api/v1/repository/{repository}/aggregatelogs { #getaggregaterepologs-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getaggregaterepologs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getaggregaterepologs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getaggregaterepologs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getaggregaterepologs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "<quay-server.example.com>/api/v1/repository/<repository_name>/<namespace>/aggregatelogs?starttime=2024-01-01&endtime=2024-06-18""
```

### exportRepoLogs { #exportrepologs }

Queues an export of the logs for the specified repository.

#### POST /api/v1/repository/{repository}/exportlogs { #exportrepologs-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #exportrepologs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #exportrepologs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #exportrepologs-request-body-schema }

Configuration for an export logs operation

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>callback_url</strong><br><br><em>optional</em>|The callback URL to invoke with a link to the exported logs</td>
  <td>string</td>
  <td><strong>callback_email</strong><br><br><em>optional</em>|The e-mail address at which to e-mail a link to the exported logs</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #exportrepologs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #exportrepologs-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -H "Accept: application/json" \
  -d '{
        "starttime": "2024-01-01",
        "endtime": "2024-06-18",
        "callback_url": "http://your-callback-url.example.com"
      }' \
  "http://<quay-server.example.com>/api/v1/repository/{repository}/exportlogs"
```

### listRepoLogs { #listrepologs }

List the logs for the specified repository.

#### GET /api/v1/repository/{repository}/logs { #listrepologs-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listrepologs-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listrepologs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time for logs. Format: "%m/%d/%Y" in UTC.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepologs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepologs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "http://<quay-server.example.com>/api/v1/repository/{repository}/logs"
```

## manifest { #manifest }

Manage the manifests of a repository.

### getManifestLabel { #getmanifestlabel }

Retrieves the label with the specific ID under the manifest.

#### GET /api/v1/repository/{repository}/manifest/{manifestref}/labels/{labelid} { #getmanifestlabel-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getmanifestlabel-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>labelid</strong> <em>required</em></td>
  <td>The ID of the label</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getmanifestlabel-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getmanifestlabel-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels/<label_id>
```

### deleteManifestLabel { #deletemanifestlabel }

Deletes an existing label from a manifest.

#### DELETE /api/v1/repository/{repository}/manifest/{manifestref}/labels/{labelid} { #deletemanifestlabel-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #deletemanifestlabel-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>labelid</strong> <em>required</em></td>
  <td>The ID of the label</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deletemanifestlabel-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deletemanifestlabel-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels/<labelid>
```

### addManifestLabel { #addmanifestlabel }

Adds a new label into the tag manifest.

#### POST /api/v1/repository/{repository}/manifest/{manifestref}/labels { #addmanifestlabel-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #addmanifestlabel-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #addmanifestlabel-request-body-schema }

Adds a label to a manifest

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>key</strong><br><br><em>required</em>|The key for the label</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value for the label</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>media_type</strong><br><br><em>required</em>|The media type for this label</td>
  <td></td>
</tr>
</tbody>
</table>


#### Responses { #addmanifestlabel-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #addmanifestlabel-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  --data '{
    "key": "<key>",
    "value": "<value>",
    "media_type": "<media_type>"
  }' \
  https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels
```

### listManifestLabels { #listmanifestlabels }

List Manifest Labels.

#### GET /api/v1/repository/{repository}/manifest/{manifestref}/labels { #listmanifestlabels-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #listmanifestlabels-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listmanifestlabels-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>filter</strong> <em>optional</em></td>
  <td>If specified, only labels matching the given prefix will be returned</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listmanifestlabels-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listmanifestlabels-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>/labels
```

### getRepoManifest { #getrepomanifest }

Get Repo Manifest.

#### GET /api/v1/repository/{repository}/manifest/{manifestref} { #getrepomanifest-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepomanifest-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepomanifest-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepomanifest-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/manifest/<manifestref>
```

## mirror { #mirror }

Mirror.

### syncCancel { #synccancel }

Update the sync_status for a given Repository’s mirroring configuration.

#### POST /api/v1/repository/{repository}/mirror/sync-cancel { #synccancel-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #synccancel-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #synccancel-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #synccancel-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/mirror/sync-cancel" \
```

### syncNow { #syncnow }

Update the sync_status for a given Repository’s mirroring configuration.

#### POST /api/v1/repository/{repository}/mirror/sync-now { #syncnow-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #syncnow-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #syncnow-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #syncnow-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/mirror/sync-now" \
     -H "Authorization: Bearer <access_token>"
```

### getRepoMirrorConfig { #getrepomirrorconfig }

Return the Mirror configuration for a given Repository.

#### GET /api/v1/repository/{repository}/mirror { #getrepomirrorconfig-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getrepomirrorconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepomirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td>&lt;&lt;_viewmirrorconfig,ViewMirrorConfig&gt;&gt;</td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepomirrorconfig-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/mirror" \
     -H "Authorization: Bearer <access_token>"
```

### changeRepoMirrorConfig { #changerepomirrorconfig }

Allow users to modifying the repository’s mirroring configuration.

#### PUT /api/v1/repository/{repository}/mirror { #changerepomirrorconfig-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #changerepomirrorconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changerepomirrorconfig-request-body-schema }

Update the repository mirroring configuration.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>is_enabled</strong><br><br><em>optional</em>|Used to enable or disable synchronizations.</td>
  <td>boolean</td>
  <td><strong>external_reference</strong><br><br><em>optional</em>|Location of the external repository.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>external_registry_username</strong><br><br><em>optional</em>|Username used to authenticate with external registry.</td>
  <td></td>
</tr>
<tr>
  <td><strong>external_registry_password</strong><br><br><em>optional</em>|Password used to authenticate with external registry.</td>
  <td></td>
  <td><strong>sync_start_date</strong><br><br><em>optional</em>|Determines the next time this repository is ready for synchronization.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>sync_interval</strong><br><br><em>optional</em>|Number of seconds after next_start_date to begin synchronizing.</td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>robot_username</strong><br><br><em>optional</em>|Username of robot which will be used for image pushes.</td>
  <td>string</td>
  <td><strong>root_rule</strong><br><br><em>optional</em>|A list of glob-patterns used to determine which tags should be synchronized.</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>external_registry_config</strong><br><br><em>optional</em>|</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>skopeo_timeout_interval</strong><br><br><em>required</em>|Number of seconds mirroring job will run before timing out.</td>
  <td>Integer</td>
</tr>
</tbody>
</table>


#### Responses { #changerepomirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changerepomirrorconfig-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/mirror" \
    -H "Authorization: Bearer <access_token>" \
    -H "Content-Type: application/json" \
    -d '{
        "is_enabled": <false>,
        "external_reference": "<external_reference>",
        "external_registry_username": "<external_registry_username>",
        "external_registry_password": "<external_registry_password>",
        "sync_start_date": "<sync_start_date>",
        "sync_interval": <sync_interval>,
        "robot_username": "<robot_username>",
        "skopeo_timeout_interval": 600,
        "root_rule": {
            "rule": "<rule>",
            "rule_type": "<rule_type>"
        }
    }'
```

### createRepoMirrorConfig { #createrepomirrorconfig }

Create a RepoMirrorConfig for a given Repository.

#### POST /api/v1/repository/{repository}/mirror { #createrepomirrorconfig-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #createrepomirrorconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createrepomirrorconfig-request-body-schema }

Create the repository mirroring configuration.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>is_enabled</strong><br><br><em>optional</em>|Used to enable or disable synchronizations.</td>
  <td>boolean</td>
  <td><strong>external_reference</strong><br><br><em>required</em>|Location of the external repository.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>external_registry_username</strong><br><br><em>optional</em>|Username used to authenticate with external registry.</td>
  <td></td>
</tr>
<tr>
  <td><strong>external_registry_password</strong><br><br><em>optional</em>|Password used to authenticate with external registry.</td>
  <td></td>
  <td><strong>sync_start_date</strong><br><br><em>required</em>|Determines the next time this repository is ready for synchronization.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>sync_interval</strong><br><br><em>required</em>|Number of seconds after next_start_date to begin synchronizing.</td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>robot_username</strong><br><br><em>required</em>|Username of robot which will be used for image pushes.</td>
  <td>string</td>
  <td><strong>root_rule</strong><br><br><em>required</em>|A list of glob-patterns used to determine which tags should be synchronized.</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>external_registry_config</strong><br><br><em>optional</em>|</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>skopeo_timeout_interval</strong><br><br><em>required</em>|Number of seconds mirroring job will run before timing out.</td>
  <td>Integer</td>
</tr>
</tbody>
</table>


#### Responses { #createrepomirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createrepomirrorconfig-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/mirror" \
    -H "Authorization: Bearer <access_token>" \
    -H "Content-Type: application/json" \
    -d '{
        "is_enabled": <is_enabled>,
        "external_reference": "<external_reference>",
        "external_registry_username": "<external_registry_username>",
        "external_registry_password": "<external_registry_password>",
        "sync_start_date": "<sync_start_date>",
        "sync_interval": <sync_interval>,
        "robot_username": "<robot_username>",
        "skopeo_timeout_interval": 600,
        "root_rule": {
            "rule": "<rule>",
            "rule_type": "<rule_type>"
        }
    }'
```

### getRepositoryMirrorHealth { #getrepositorymirrorhealth }

Return health status for repository mirroring operations.

#### GET /api/v1/repository/mirror/health { #getrepositorymirrorhealth-get }

**Authorizations:** oauth2_implicit (**super:user** for global queries; organization membership or user administration for namespace-scoped queries)

Returns HTTP `200` when mirroring is healthy and HTTP `503` when unhealthy.

This endpoint requires a fresh login. A validated OAuth or SSO token satisfies the check. A password-based browser session must be within `FRESH_LOGIN_TIMEOUT` (default: `10m`). Robot accounts cannot call this endpoint.

Access control:

- Without the `namespace` query parameter, the caller must be a superuser with full access, or a global read-only superuser.
- With `namespace`, organization members can query their organization. For a user namespace, the caller must be that user or have user-admin permission. Superusers can query any namespace.

For a global summary without per-repository samples, superusers can also call `GET /api/v1/superuser/mirror/health`. See [getSuperUserRepositoryMirrorHealth](#getsuperuserrepositorymirrorhealth).

#### Query parameters { #getrepositorymirrorhealth-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>namespace</strong> <em>optional</em></td>
  <td>Filter the health check to a specific namespace</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>detailed</strong> <em>optional</em></td>
  <td>Include per-repository breakdown</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>Maximum repositories in the detailed response when <code>detailed=true</code> (default: 100, max: 1000)</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>offset</strong> <em>optional</em></td>
  <td>Offset into the sorted mirror list for paginated details (default: 0)</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #getrepositorymirrorhealth-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Mirroring is healthy</td>
  <td>object</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Namespace not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>503</td>
  <td>Mirroring is unhealthy</td>
  <td>object</td>
</tr>
</tbody>
</table>


#### Example commands { #getrepositorymirrorhealth-example-commands }

Query health for a namespace that you can administer. Include `detailed=true` for a per-repository breakdown:

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/mirror/health?namespace=<orgname>&detailed=true" \
     -H "Authorization: Bearer <access_token>"
```

Query global mirror health as a superuser with full access:

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/mirror/health" \
     -H "Authorization: Bearer <access_token>"
```

Substitute an OAuth access token that includes the `super:user` scope for global queries. For namespace-scoped queries, use a token or fresh login session for an organization member or namespace administrator.

```json title="Example output"
{
  "healthy": true,
  "workers": {
    "active": 1,
    "configured": 1,
    "status": "healthy"
  },
  "repositories": {
    "total": 0,
    "syncing": 0,
    "completed": 0,
    "failed": 0,
    "never_run": 0,
    "details": [],
    "pagination": {
      "limit": 100,
      "offset": 0,
      "has_more": false
    }
  },
  "tags_pending": 0,
  "last_check": "2026-07-16T20:11:54.820064Z",
  "issues": []
}
```

For metric names, example Prometheus queries, and health determination logic, see [Monitoring repository mirroring](https://docs.redhat.com/en/documentation/red_hat_quay/5/html-single/manage_red_hat_quay/index#mirroring-metrics-health).

## org_mirror { #org-mirror }

Organization-level repository mirroring API endpoints.

Enables users to configure a single mirroring task to replicate all repositories from a source namespace (e.g., Harbor project, Quay organization) into a target Quay organization.

### createOrgMirrorConfig { #createorgmirrorconfig }

Create organization mirror configuration.

#### POST /api/v1/organization/{orgname}/mirror { #createorgmirrorconfig-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Request body schema (application/json) { #createorgmirrorconfig-request-body-schema }

Create organization mirror configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>external_registry_type</strong><br><br><em>required</em>|Type of source registry (e.g. <code>quay</code>, <code>harbor</code>)</td>
  <td>string</td>
  <td><strong>external_registry_url</strong><br><br><em>required</em>|URL of the source registry</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>external_namespace</strong><br><br><em>required</em>|Source namespace/project name</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>robot_username</strong><br><br><em>required</em>|Robot account for creating repos (format: orgname+robotname)</td>
  <td>string</td>
  <td><strong>visibility</strong><br><br><em>required</em>|Visibility for created repositories (<code>public</code> or <code>private</code>)</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>sync_interval</strong><br><br><em>required</em>|Seconds between syncs (minimum 60)</td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>sync_start_date</strong><br><br><em>required</em>|Initial sync time (ISO 8601 format, e.g. <code>2025-01-01T00:00:00Z</code>)</td>
  <td>string</td>
  <td><strong>is_enabled</strong><br><br><em>optional</em>|Enable or disable mirroring</td>
</tr>
<tr>
  <td>boolean</td>
  <td><strong>external_registry_username</strong><br><br><em>optional</em>|Username for source registry authentication</td>
  <td></td>
</tr>
<tr>
  <td><strong>external_registry_password</strong><br><br><em>optional</em>|Password for source registry authentication</td>
  <td></td>
  <td><strong>external_registry_config</strong><br><br><em>optional</em>|TLS and proxy settings</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>repository_filters</strong><br><br><em>optional</em>|Glob patterns for filtering repositories</td>
  <td>array of string</td>
</tr>
<tr>
  <td><strong>skopeo_timeout</strong><br><br><em>optional</em>|Timeout for Skopeo operations in seconds</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #createorgmirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorgmirrorconfig-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{"external_registry_type": "quay", "external_registry_url": "https://quay.example.com", "external_namespace": "<source_namespace>", "robot_username": "<orgname>+<robotname>", "visibility": "private", "sync_interval": 3600, "sync_start_date": "2025-01-01T00:00:00Z", "is_enabled": true}' \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror
```

### getOrgMirrorConfig { #getorgmirrorconfig }

Get the organization-level mirror configuration.

#### GET /api/v1/organization/{orgname}/mirror { #getorgmirrorconfig-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #getorgmirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgmirrorconfig-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror
```

### listOrgMirrorRepositories { #listorgmirrorrepositories }

List all discovered repositories from source namespace.

```
Query Parameters:
    page (int): Page number, default 1
    limit (int): Items per page, default 100, max 500

Returns:
    JSON object with:
        - repositories: List of repository objects
        - page: Current page number
        - limit: Items per page
        - total: Total number of matching repositories
        - has_next: Whether there are more pages
```

#### GET /api/v1/organization/{orgname}/mirror/repositories { #listorgmirrorrepositories-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #listorgmirrorrepositories-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorgmirrorrepositories-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror/repositories?page=1&limit=100"
```

### syncOrgMirrorNow { #syncorgmirrornow }

Trigger immediate discovery and sync for the organization.

```
Sets sync_status to SYNC_NOW and sync_start_date to now for
immediate pickup by the repomirrorworker.

Returns 204 on success, 404 if config not found or already syncing.
```

#### POST /api/v1/organization/{orgname}/mirror/sync-now { #syncorgmirrornow-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #syncorgmirrornow-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #syncorgmirrornow-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror/sync-now
```

### updateOrgMirrorConfig { #updateorgmirrorconfig }

Update organization mirror configuration.

#### PUT /api/v1/organization/{orgname}/mirror { #updateorgmirrorconfig-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Request body schema (application/json) { #updateorgmirrorconfig-request-body-schema }

Update organization mirror configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>is_enabled</strong><br><br><em>optional</em>|</td>
  <td>boolean</td>
  <td><strong>external_registry_url</strong><br><br><em>optional</em>|</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>external_namespace</strong><br><br><em>optional</em>|</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>robot_username</strong><br><br><em>optional</em>|</td>
  <td>string</td>
  <td><strong>visibility</strong><br><br><em>optional</em>|</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>sync_interval</strong><br><br><em>optional</em>|</td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>sync_start_date</strong><br><br><em>optional</em>|</td>
  <td>string</td>
  <td><strong>external_registry_username</strong><br><br><em>optional</em>|</td>
</tr>
<tr>
  <td></td>
  <td><strong>external_registry_password</strong><br><br><em>optional</em>|</td>
  <td></td>
</tr>
<tr>
  <td><strong>external_registry_config</strong><br><br><em>optional</em>|</td>
  <td>object</td>
  <td><strong>repository_filters</strong><br><br><em>optional</em>|</td>
</tr>
<tr>
  <td>array of string</td>
  <td><strong>skopeo_timeout</strong><br><br><em>optional</em>|</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #updateorgmirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorgmirrorconfig-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{"is_enabled": true, "sync_interval": 7200}' \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror
```

### verifyOrgMirrorConnection { #verifyorgmirrorconnection }

Verify connection to source registry.

```
Tests connectivity, authentication, and TLS configuration without
triggering a full sync operation. Useful for validating configuration
before enabling mirroring.

Returns:
    JSON object with:
        - success: Boolean indicating if connection was successful
        - message: Human-readable status message
```

#### POST /api/v1/organization/{orgname}/mirror/verify { #verifyorgmirrorconnection-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #verifyorgmirrorconnection-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #verifyorgmirrorconnection-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror/verify
```

### cancelOrgMirrorSync { #cancelorgmirrorsync }

Cancel ongoing discovery or sync operation.

```
Transitions the config to CANCEL status from any state except already CANCEL.
The worker detects the CANCEL status and propagates it to associated repository
syncs during tag processing. Repo status changes are applied when the worker
picks up the cancellation request, not immediately.

Returns 204 on success, 404 if config not found, 400 if already cancelled.
```

#### POST /api/v1/organization/{orgname}/mirror/sync-cancel { #cancelorgmirrorsync-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #cancelorgmirrorsync-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #cancelorgmirrorsync-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror/sync-cancel
```

### deleteOrgMirrorConfig { #deleteorgmirrorconfig }

Delete organization mirror configuration.

#### DELETE /api/v1/organization/{orgname}/mirror { #deleteorgmirrorconfig-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #deleteorgmirrorconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorgmirrorconfig-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<orgname>/mirror
```

## capabilities { #capabilities }

Registry capabilities API endpoint.

### getRegistryCapabilities { #getregistrycapabilities }

Get registry capabilities.

Returns information about supported registry features including sparse manifest support and required architectures.

#### GET /api/v1/registry/capabilities { #getregistrycapabilities-get }

\*\*\*Authorizations: \*\*\*

#### Responses { #getregistrycapabilities-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getregistrycapabilities-example-command }

```terminal
$ curl -X GET \
  "https://quay-server.example.com/api/v1/registry/capabilities" \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json"
```

## namespacequota { #namespacequota }

Namespacequota.

### listUserQuota { #listuserquota }

List User Quota.

#### GET /api/v1/user/quota { #listuserquota-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Responses { #listuserquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listuserquota-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/user/quota" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganizationQuotaLimit { #getorganizationquotalimit }

Get Organization Quota Limit.

#### GET /api/v1/organization/{orgname}/quota/{quota_id}/limit/{limit_id} { #getorganizationquotalimit-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getorganizationquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>limit_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationquotalimit-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>/limit/<limit_id>" \
     -H "Authorization: Bearer <access_token>"
```

### changeOrganizationQuotaLimit { #changeorganizationquotalimit }

Change Organization Quota Limit.

#### PUT /api/v1/organization/{orgname}/quota/{quota_id}/limit/{limit_id} { #changeorganizationquotalimit-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeorganizationquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>limit_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeorganizationquotalimit-request-body-schema }

Description of changing organization quota limit

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>type</strong><br><br><em>optional</em>|Type of quota limit: "Warning" or "Reject"</td>
  <td>string</td>
  <td><strong>threshold_percent</strong><br><br><em>optional</em>|Quota threshold, in percent of quota</td>
</tr>
<tr>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #changeorganizationquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeorganizationquotalimit-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>/limit/<limit_id>" \
     -H "Authorization: Bearer <access_token>" \
     -H "Content-Type: application/json" \
     -d '{
           "type": "<type>",
           "threshold_percent": <threshold_percent>
         }'
```

### deleteOrganizationQuotaLimit { #deleteorganizationquotalimit }

Delete Organization Quota Limit.

#### DELETE /api/v1/organization/{orgname}/quota/{quota_id}/limit/{limit_id} { #deleteorganizationquotalimit-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteorganizationquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>limit_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationquotalimit-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>/limit/<limit_id>" \
     -H "Authorization: Bearer <access_token>"
```

### createOrganizationQuotaLimit { #createorganizationquotalimit }

Create Organization Quota Limit.

#### POST /api/v1/organization/{orgname}/quota/{quota_id}/limit { #createorganizationquotalimit-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #createorganizationquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationquotalimit-request-body-schema }

Description of a new organization quota limit

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>type</strong><br><br><em>required</em>|Type of quota limit: "Warning" or "Reject"</td>
  <td>string</td>
  <td><strong>threshold_percent</strong><br><br><em>required</em>|Quota threshold, in percent of quota</td>
</tr>
<tr>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationquotalimit-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>/limit" \
     -H "Authorization: Bearer <access_token>" \
     -H "Content-Type: application/json" \
     -d '{
           "limit_bytes": 21474836480,
           "type": "Reject",
           "threshold_percent": 90
         }'
```

### listOrganizationQuotaLimit { #listorganizationquotalimit }

List Organization Quota Limit.

#### GET /api/v1/organization/{orgname}/quota/{quota_id}/limit { #listorganizationquotalimit-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #listorganizationquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorganizationquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorganizationquotalimit-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>/limit" \
     -H "Authorization: Bearer <access_token>"
```

### getUserQuotaLimit { #getuserquotalimit }

Get User Quota Limit.

#### GET /api/v1/user/quota/{quota_id}/limit/{limit_id} { #getuserquotalimit-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getuserquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>limit_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserquotalimit-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/user/quota/{quota_id}/limit/{limit_id}" \
  -H "Authorization: Bearer <access_token>"
```

### listUserQuotaLimit { #listuserquotalimit }

List User Quota Limit.

#### GET /api/v1/user/quota/{quota_id}/limit { #listuserquotalimit-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #listuserquotalimit-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listuserquotalimit-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listuserquotalimit-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/user/quota/{quota_id}/limit" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganizationQuota { #getorganizationquota }

Get Organization Quota.

#### GET /api/v1/organization/{orgname}/quota/{quota_id} { #getorganizationquota-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getorganizationquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationquota-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>" \
     -H "Authorization: Bearer <access_token>"S
```

### changeOrganizationQuota { #changeorganizationquota }

Change Organization Quota.

#### PUT /api/v1/organization/{orgname}/quota/{quota_id} { #changeorganizationquota-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeorganizationquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeorganizationquota-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>optional</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
  <td><strong>limits</strong><br><br><em>optional</em>|Human readable storage capacity of the organization. Accepts SI units like Mi, Gi, or Ti, as well as non-standard units like GB or MB. Must be mutually exclusive with <code>limit_bytes</code>.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changeorganizationquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeorganizationquota-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>" \
     -H "Authorization: Bearer <access_token>" \
     -H "Content-Type: application/json" \
     -d '{                                
         "limit_bytes": <limit_in_bytes>
     }' 
```

### deleteOrganizationQuota { #deleteorganizationquota }

Delete Organization Quota.

#### DELETE /api/v1/organization/{orgname}/quota/{quota_id} { #deleteorganizationquota-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteorganizationquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationquota-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota/<quota_id>" \
     -H "Authorization: Bearer <access_token>"
```

### createOrganizationQuota { #createorganizationquota }

Create a new organization quota.

#### POST /api/v1/organization/{orgname}/quota { #createorganizationquota-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #createorganizationquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationquota-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>required</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
  <td><strong>limits</strong><br><br><em>optional</em>|Human readable storage capacity of the organization. Accepts SI units like Mi, Gi, or Ti, as well as non-standard units like GB or MB. Must be mutually exclusive with <code>limit_bytes</code>.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationquota-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/quota" \
     -H "Authorization: Bearer <access_token>" \
     -H "Content-Type: application/json" \
     -d '{
         "limit_bytes": 10737418240,
         "limits": "10 Gi"
     }'
```

### listOrganizationQuota { #listorganizationquota }

List Organization Quota.

#### GET /api/v1/organization/{orgname}/quota { #listorganizationquota-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #listorganizationquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorganizationquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorganizationquota-example-command }

```terminal
$ curl -k -X GET -H "Authorization: Bearer <token>" -H 'Content-Type: application/json'  https://<quay-server.example.com>/api/v1/organization/<organization_name>/quota
```

### getUserQuota { #getuserquota }

Get User Quota.

#### GET /api/v1/user/quota/{quota_id} { #getuserquota-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getuserquota-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserquota-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserquota-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/user/quota/{quota_id}" \
  -H "Authorization: Bearer <access_token>"
```

## namespacenotification { #namespacenotification }

List, create, and manage namespace-level quota notifications.

### createOrgNotification { #createorgnotification }

Create Org Notification.

#### POST /api/v1/organization/{orgname}/notifications { #createorgnotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #createorgnotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorgnotification-request-body-schema }

Create a notification for an organization namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>event</strong><br><br><em>required</em></td>
  <td>The event that triggers this notification. Options include <code>quota_warning</code> and <code>quota_error</code>. Warning-type quota limits trigger <code>quota_warning</code> notifications. Reject-type limits trigger <code>quota_error</code> notifications. Deleting a quota configuration automatically removes all associated <code>quota_warning</code> and <code>quota_error</code> notification rules for that namespace to prevent orphaned settings. Recreating a quota requires setting up new notification rules.</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>method</strong><br><br><em>required</em></td>
  <td>The notification delivery method. Options include <code>email</code>, <code>slack</code>, <code>webhook</code>, <code>quay_notification</code>, <code>flowdock</code>, and <code>hipchat</code>.</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>config</strong><br><br><em>required</em></td>
  <td>JSON configuration for the notification method. Configuration varies by method type. For the <code>email</code> method at the organization level, providing an empty object (<code>"config": {}</code>) is valid because recipient routing is handled server-side. Notifications are automatically routed to the organization's <code>contact_email</code> if configured; otherwise, they are sent to all organization administrators. Unlike repository-level email notifications, no explicit email address is required in <code>config</code>.</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>eventConfig</strong><br><br><em>required</em>|JSON configuration for filtering which events trigger the notification.</td>
  <td>object</td>
  <td><strong>title</strong><br><br><em>optional</em>|Optional user-friendly title for the notification.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createorgnotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorgnotification-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
-H "Content-Type: application/json" \
--data '{
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "eventConfig": {}
}' \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
```

### listOrgNotifications { #listorgnotifications }

List Org Notifications.

#### GET /api/v1/organization/{orgname}/notifications { #listorgnotifications-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin** or global read-only **superuser**)

#### Path parameters { #listorgnotifications-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorgnotifications-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorgnotifications-example-command }

```terminal
$ curl -X GET \
-H "Authorization: Bearer <bearer_token>" \
-H "Accept: application/json" \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications
```

#### Example output { #listorgnotifications-example-output }

```json
{
"notifications": [
    {
    "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "title": "Quota Warning Alert",
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "event_config": {},
    "number_of_failures": 0
    }
]
}
```

### getOrgNotification { #getorgnotification }

Get Org Notification.

#### GET /api/v1/organization/{orgname}/notifications/{uuid} { #getorgnotification-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin** or global read-only **superuser**)

#### Path parameters { #getorgnotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorgnotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgnotification-example-command }

```terminal
$ curl -X GET \
-H "Authorization: Bearer <bearer_token>" \
-H "Accept: application/json" \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>
```

#### Example output { #getorgnotification-example-output }

```json
{
"notifications": [
    {
    "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "title": "Quota Warning Alert",
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "event_config": {},
    "number_of_failures": 0
    }
]
}
```

### deleteOrgNotification { #deleteorgnotification }

Delete Org Notification.

#### DELETE /api/v1/organization/{orgname}/notifications/{uuid} { #deleteorgnotification-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorgnotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorgnotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorgnotification-example-command }

```terminal
$ curl -X DELETE \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>
```

### testOrgNotification { #testorgnotification }

Test Org Notification.

#### POST /api/v1/organization/{orgname}/notifications/{uuid}/test { #testorgnotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #testorgnotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #testorgnotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #testorgnotification-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>/test
```

#### Example output { #testorgnotification-example-output }

```json
{}
```

!!! note

    For **email** notifications, if an organization contact email is set, the test notification is routed to that address. Otherwise, email notifications default to all organization administrators. For other methods such as Slack or webhook, routing follows the notification `config`.

### resetOrgNotificationFailures { #resetorgnotificationfailures }

Reset Org Notification Failures.

#### POST /api/v1/organization/{orgname}/notifications/{uuid} { #resetorgnotificationfailures-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #resetorgnotificationfailures-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #resetorgnotificationfailures-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #resetorgnotificationfailures-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/organization/<orgname>/notifications/<uuid>
```

### createUserNotification { #createusernotification }

Create User Notification.

#### POST /api/v1/user/namespacenotifications { #createusernotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Request body schema (application/json) { #createusernotification-request-body-schema }

Create a notification for a user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>event</strong><br><br><em>required</em></td>
  <td>The event that triggers this notification. Options include <code>quota_warning</code> and <code>quota_error</code>. Warning-type quota limits trigger <code>quota_warning</code> notifications. Reject-type limits trigger <code>quota_error</code> notifications. Deleting a quota configuration automatically removes all associated <code>quota_warning</code> and <code>quota_error</code> notification rules for that namespace to prevent orphaned settings. Recreating a quota requires setting up new notification rules.</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>method</strong><br><br><em>required</em></td>
  <td>The notification delivery method. Options include <code>email</code>, <code>slack</code>, <code>webhook</code>, <code>quay_notification</code>, <code>flowdock</code>, and <code>hipchat</code>.</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>config</strong><br><br><em>required</em></td>
  <td>JSON configuration for the notification method. Configuration varies by method type. For the <code>email</code> method on a user namespace, providing an empty object (<code>"config": {}</code>) is valid because recipient routing is handled server-side and notifications are sent to the user account email address.</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>eventConfig</strong><br><br><em>required</em>|JSON configuration for filtering which events trigger the notification.</td>
  <td>object</td>
  <td><strong>title</strong><br><br><em>optional</em>|Optional user-friendly title for the notification.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createusernotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createusernotification-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
-H "Content-Type: application/json" \
--data '{
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "eventConfig": {}
}' \
https://<quay-server.example.com>/api/v1/user/namespacenotifications
```

### listUserNotifications { #listusernotifications }

List User Notifications.

#### GET /api/v1/user/namespacenotifications { #listusernotifications-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Responses { #listusernotifications-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listusernotifications-example-command }

```terminal
$ curl -X GET \
-H "Authorization: Bearer <bearer_token>" \
-H "Accept: application/json" \
https://<quay-server.example.com>/api/v1/user/namespacenotifications
```

#### Example output { #listusernotifications-example-output }

```json
{
"notifications": [
    {
    "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "title": "Quota Warning Alert",
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "event_config": {},
    "number_of_failures": 0
    }
]
}
```

### getUserNamespaceNotification { #getusernamespacenotification }

Get User Namespace Notification.

#### GET /api/v1/user/namespacenotifications/{uuid} { #getusernamespacenotification-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin** or global read-only **superuser**)

#### Path parameters { #getusernamespacenotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getusernamespacenotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getusernamespacenotification-example-command }

```terminal
$ curl -X GET \
-H "Authorization: Bearer <bearer_token>" \
-H "Accept: application/json" \
https://<quay-server.example.com>/api/v1/user/namespacenotifications/<uuid>
```

#### Example output { #getusernamespacenotification-example-output }

```json
{
"notifications": [
    {
    "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "title": "Quota Warning Alert",
    "event": "quota_warning",
    "method": "email",
    "config": {},
    "event_config": {},
    "number_of_failures": 0
    }
]
}
```

### deleteUserNotification { #deleteusernotification }

Delete User Notification.

#### DELETE /api/v1/user/namespacenotifications/{uuid} { #deleteusernotification-delete }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #deleteusernotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteusernotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteusernotification-example-command }

```terminal
$ curl -X DELETE \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/user/namespacenotifications/<uuid>
```

### testUserNamespaceNotification { #testusernamespacenotification }

Test User Namespace Notification.

#### POST /api/v1/user/namespacenotifications/{uuid}/test { #testusernamespacenotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #testusernamespacenotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #testusernamespacenotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #testusernamespacenotification-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/user/namespacenotifications/<uuid>/test
```

#### Example output { #testusernamespacenotification-example-output }

```json
{}
```

!!! note

    For **email** notifications, the test notification is routed to the user account email address. For other methods such as Slack or webhook, routing follows the notification `config`.

### resetUserNamespaceNotificationFailures { #resetusernamespacenotificationfailures }

Reset User Namespace Notification Failures.

#### POST /api/v1/user/namespacenotifications/{uuid} { #resetusernamespacenotificationfailures-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #resetusernamespacenotificationfailures-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The uuid of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #resetusernamespacenotificationfailures-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #resetusernamespacenotificationfailures-example-command }

```terminal
$ curl -X POST \
-H "Authorization: Bearer <bearer_token>" \
https://<quay-server.example.com>/api/v1/user/namespacenotifications/{uuid}
```

## organization { #organization }

Manage organizations, members and OAuth applications.

### createOrganization { #createorganization }

Create a new organization.

#### POST /api/v1/organization/ { #createorganization-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Request body schema (application/json) { #createorganization-request-body-schema }

Description of a new organization.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>required</em>|Organization username</td>
  <td>string</td>
  <td><strong>email</strong><br><br><em>optional</em>|Organization contact email</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>recaptcha_response</strong><br><br><em>optional</em>|The (may be disabled) recaptcha response code for verification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createorganization-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganization-example-command }

```terminal
$ curl -X POST   -H "Authorization: Bearer <bearer_token>" -H "Content-Type: application/json"   -d '{
    "name": "<new_organization_name>"
  }'   "https://<quay-server.example.com>/api/v1/organization/"
```

### validateProxyCacheConfig { #validateproxycacheconfig }

Validate Proxy Cache Config.

#### POST /api/v1/organization/{orgname}/validateproxycache { #validateproxycacheconfig-post }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #validateproxycacheconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #validateproxycacheconfig-request-body-schema }

Proxy cache configuration for an organization

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>upstream_registry</strong><br><br><em>required</em>|Name of the upstream registry that is to be cached</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #validateproxycacheconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>202</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #validateproxycacheconfig-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/{orgname}/validateproxycache" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "upstream_registry": "<upstream_registry>"
        "upstream_registry_username": "your_robot_account_username"
        "upstream_registry_password": "your_robot_account_password"
      }'
```

### getOrganizationCollaborators { #getorganizationcollaborators }

List outside collaborators of the specified organization.

#### GET /api/v1/organization/{orgname}/collaborators { #getorganizationcollaborators-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationcollaborators-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationcollaborators-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationcollaborators-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/{orgname}/collaborators" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganizationApplication { #getorganizationapplication }

Retrieves the application with the specified client_id under the specified organization.

#### GET /api/v1/organization/{orgname}/applications/{client_id} { #getorganizationapplication-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationapplication-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationapplication-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationapplication-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications/<client_id>" \
  -H "Authorization: Bearer <access_token>"
```

### updateOrganizationApplication { #updateorganizationapplication }

Updates an application under this organization.

#### PUT /api/v1/organization/{orgname}/applications/{client_id} { #updateorganizationapplication-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #updateorganizationapplication-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateorganizationapplication-request-body-schema }

Description of an updated application.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>required</em>|The name of the application</td>
  <td>string</td>
  <td><strong>redirect_uri</strong><br><br><em>required</em>|The URI for the application's OAuth redirect</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>application_uri</strong><br><br><em>required</em>|The URI for the application's homepage</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>description</strong><br><br><em>optional</em>|The human-readable description for the application</td>
  <td>string</td>
  <td><strong>avatar_email</strong><br><br><em>optional</em>|The e-mail address of the avatar to use for the application</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #updateorganizationapplication-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorganizationapplication-example-command }

```terminal
$ curl -X PUT "https://quay-server.example.com/api/v1/organization/test/applications/12345" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "name": "Updated Application Name",
        "redirect_uri": "https://example.com/oauth/callback",
        "application_uri": "https://example.com",
        "description": "Updated description for the application",
        "avatar_email": "avatar@example.com"
      }'
```

### deleteOrganizationApplication { #deleteorganizationapplication }

Deletes the application under this organization.

#### DELETE /api/v1/organization/{orgname}/applications/{client_id} { #deleteorganizationapplication-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationapplication-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationapplication-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationapplication-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/{orgname}/applications/{client_id}" \
  -H "Authorization: Bearer <access_token>"
```

### createOrganizationApplication { #createorganizationapplication }

Creates a new application under this organization.

#### POST /api/v1/organization/{orgname}/applications { #createorganizationapplication-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #createorganizationapplication-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationapplication-request-body-schema }

Description of a new organization application.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>required</em>|The name of the application</td>
  <td>string</td>
  <td><strong>redirect_uri</strong><br><br><em>optional</em>|The URI for the application's OAuth redirect</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>application_uri</strong><br><br><em>optional</em>|The URI for the application's homepage</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>description</strong><br><br><em>optional</em>|The human-readable description for the application</td>
  <td>string</td>
  <td><strong>avatar_email</strong><br><br><em>optional</em>|The e-mail address of the avatar to use for the application</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationapplication-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationapplication-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "name": "<app_name>",
        "redirect_uri": "<redirect_uri>",
        "application_uri": "<application_uri>",
        "description": "<app_description>",
        "avatar_email": "<avatar_email>"
      }'
```

### createOrganizationApplicationToken { #createorganizationapplicationtoken }

Create a new OAuth API token for the specified organization application.

#### POST /api/v1/organization/{orgname}/applications/{client_id}/tokens { #createorganizationapplicationtoken-post }

Create a scoped OAuth API token for automation workflows. The bearer token secret is returned only in this response.

**Authorizations:** oauth2_implicit (**org:admin**)

#### Path parameters { #createorganizationapplicationtoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID of the organization application</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationapplicationtoken-request-body-schema }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>required</em>|User-facing token name. Leading and trailing whitespace is trimmed before storage.</td>
  <td>string</td>
  <td><strong>scope</strong><br><br><em>required</em>|Space- or comma-separated OAuth scope string, for example <code>repo:read repo:write</code></td>
</tr>
<tr>
  <td>string</td>
  <td><strong>expiration</strong><br><br><em>optional</em>|Token lifetime in seconds. Defaults to approximately 10 years when omitted.</td>
  <td>integer</td>
</tr>
</tbody>
</table>


```json title="Example request body"
{
  "name": "ci-job-token",
  "scope": "repo:read,repo:write",
  "expiration": 2592000
}
```

#### Responses { #createorganizationapplicationtoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful creation</td>
  <td>OAuth application token object including <code>token</code></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationapplicationtoken-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications/<client_id>/tokens" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "ci-job-token",
    "scope": "repo:read repo:write",
    "expiration": 2592000
  }'
```

```json title="Example response"
{
  "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
  "name": "ci-job-token",
  "scope": "repo:read repo:write",
  "expires_at": "2026-08-14T10:00:00Z",
  "created": "2026-07-15T10:00:00Z",
  "created_by": "quayadmin",
  "last_accessed": null,
  "token": "string..."
}
```

### listOrganizationApplicationTokens { #listorganizationapplicationtokens }

List OAuth API tokens for the specified organization application.

#### GET /api/v1/organization/{orgname}/applications/{client_id}/tokens { #listorganizationapplicationtokens-get }

Return token metadata for the specified application. The bearer token secret is not included in list responses.

**Authorizations:** oauth2_implicit (**org:admin**)

#### Path parameters { #listorganizationapplicationtokens-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID of the organization application</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listorganizationapplicationtokens-query-parameters }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>next_page</strong><br><br><em>optional</em>|Pagination token from a previous response</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorganizationapplicationtokens-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td>Object with <code>tokens</code> array and optional <code>next_page</code></td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorganizationapplicationtokens-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications/<client_id>/tokens" \
  -H "Authorization: Bearer <access_token>"
```

```json title="Example response"
{
  "tokens": [
    {
      "uuid": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
      "name": "ci-job-token",
      "scope": "repo:read repo:write",
      "expires_at": "2026-08-14T10:00:00Z",
      "created": "2026-07-15T10:00:00Z",
      "created_by": "quayadmin",
      "last_accessed": null
    }
  ],
  "next_page": null
}
```

### deleteOrganizationApplicationToken { #deleteorganizationapplicationtoken }

Revoke a specific OAuth API token for the specified organization application.

#### DELETE /api/v1/organization/{orgname}/applications/{client_id}/tokens/{token_uuid} { #deleteorganizationapplicationtoken-delete }

**Authorizations:** oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationapplicationtoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID of the organization application</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>token_uuid</strong> <em>required</em></td>
  <td>The UUID of the OAuth API token</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationapplicationtoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful revocation</td>
  <td>No content</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationapplicationtoken-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications/<client_id>/tokens/<token_uuid>" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganizationApplications { #getorganizationapplications }

List the applications for the specified organization.

#### GET /api/v1/organization/{orgname}/applications { #getorganizationapplications-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationapplications-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationapplications-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationapplications-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/applications" \
  -H "Authorization: Bearer <access_token>"
```

### getProxyCacheConfig { #getproxycacheconfig }

Retrieves the proxy cache configuration of the organization.

#### GET /api/v1/organization/{orgname}/proxycache { #getproxycacheconfig-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getproxycacheconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getproxycacheconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getproxycacheconfig-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/{orgname}/proxycache" \
  -H "Authorization: Bearer <access_token>"
```

### deleteProxyCacheConfig { #deleteproxycacheconfig }

Delete proxy cache configuration for the organization.

#### DELETE /api/v1/organization/{orgname}/proxycache { #deleteproxycacheconfig-delete }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #deleteproxycacheconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteproxycacheconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteproxycacheconfig-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/{orgname}/proxycache" \
  -H "Authorization: Bearer <access_token>"
```

### createProxyCacheConfig { #createproxycacheconfig }

Creates proxy cache configuration for the organization.

#### POST /api/v1/organization/{orgname}/proxycache { #createproxycacheconfig-post }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #createproxycacheconfig-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createproxycacheconfig-request-body-schema }

Proxy cache configuration for an organization

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>upstream_registry</strong><br><br><em>required</em>|Name of the upstream registry that is to be cached</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createproxycacheconfig-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createproxycacheconfig-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/proxycache" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "upstream_registry": "<upstream_registry>"
        "upstream_registry_username": "your_robot_account_username"
        "upstream_registry_password": "your_robot_account_password"
      }'
```

### getOrganizationMember { #getorganizationmember }

Retrieves the details of a member of the organization.

#### GET /api/v1/organization/{orgname}/members/{membername} { #getorganizationmember-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationmember-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>membername</strong> <em>required</em></td>
  <td>The username of the organization member</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationmember-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationmember-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/members/<membername>" \
  -H "Authorization: Bearer <access_token>"
```

### removeOrganizationMember { #removeorganizationmember }

Removes a member from an organization, revoking all its repository priviledges and removing it from all teams in the organization.

#### DELETE /api/v1/organization/{orgname}/members/{membername} { #removeorganizationmember-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #removeorganizationmember-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>membername</strong> <em>required</em></td>
  <td>The username of the organization member</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #removeorganizationmember-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #removeorganizationmember-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<orgname>/members/<membername>" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganizationMembers { #getorganizationmembers }

List the human members of the specified organization.

#### GET /api/v1/organization/{orgname}/members { #getorganizationmembers-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationmembers-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationmembers-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationmembers-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/members" \
  -H "Authorization: Bearer <access_token>"
```

### getOrganization { #getorganization }

Get the details for the specified organization.

#### GET /api/v1/organization/{orgname} { #getorganization-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getorganization-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganization-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganization-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>"
```

### changeOrganizationDetails { #changeorganizationdetails }

Change the details for the specified organization.

#### PUT /api/v1/organization/{orgname} { #changeorganizationdetails-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #changeorganizationdetails-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeorganizationdetails-request-body-schema }

Description of updates for an existing organization

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>optional</em>|The new name for the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changeorganizationdetails-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeorganizationdetails-example-command }

```
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>"
```

### deleteAdminedOrganization { #deleteadminedorganization }

Deletes the specified organization.

#### DELETE /api/v1/organization/{orgname} { #deleteadminedorganization-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteadminedorganization-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteadminedorganization-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteadminedorganization-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>"
```

### getApplicationInformation { #getapplicationinformation }

Get information on the specified application.

#### GET /api/v1/app/{client_id} { #getapplicationinformation-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getapplicationinformation-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>client_id</strong> <em>required</em></td>
  <td>The OAuth client ID</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getapplicationinformation-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getapplicationinformation-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/app/<client_id>" \
  -H "Authorization: Bearer <access_token>"
```

## permission { #permission }

Manage repository permissions.

### getUserTransitivePermission { #getusertransitivepermission }

Get the fetch the permission for the specified user.

#### GET /api/v1/repository/{repository}/permissions/user/{username}/transitive { #getusertransitivepermission-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getusertransitivepermission-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td>The username of the user to which the permissions apply</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getusertransitivepermission-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getusertransitivepermission-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "https://quay-server.example.com/api/v1/repository/<repository_path>/permissions/user/<username>/transitive"
```

### getUserPermissions { #getuserpermissions }

Get the permission for the specified user.

#### GET /api/v1/repository/{repository}/permissions/user/{username} { #getuserpermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getuserpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td>The username of the user to which the permission applies</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserpermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "https://quay-server.example.com/api/v1/repository/<repository_path>/permissions/user/<username>"
```

### changeUserPermissions { #changeuserpermissions }

Update the perimssions for an existing repository.

#### PUT /api/v1/repository/{repository}/permissions/user/{username} { #changeuserpermissions-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #changeuserpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td>The username of the user to which the permission applies</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeuserpermissions-request-body-schema }

Description of a user permission.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>role</strong><br><br><em>required</em>|Role to use for the user</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changeuserpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeuserpermissions-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{"role": "admin"}' \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>
```

### deleteUserPermissions { #deleteuserpermissions }

Delete the permission for the user.

#### DELETE /api/v1/repository/{repository}/permissions/user/{username} { #deleteuserpermissions-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deleteuserpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td>The username of the user to which the permission applies</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteuserpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command  { #deleteuserpermissions-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>
```

### getTeamPermissions { #getteampermissions }

Fetch the permission for the specified team.

#### GET /api/v1/repository/{repository}/permissions/team/{teamname} { #getteampermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getteampermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team to which the permission applies</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getteampermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getteampermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/permissions/team/<teamname>"
```

### changeTeamPermissions { #changeteampermissions }

Update the existing team permission.

#### PUT /api/v1/repository/{repository}/permissions/team/{teamname} { #changeteampermissions-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #changeteampermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team to which the permission applies</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeteampermissions-request-body-schema }

Description of a team permission.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>role</strong><br><br><em>required</em>|Role to use for the team</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changeteampermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"role": "<role>"}' \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/permissions/team/<teamname>"
```

### deleteTeamPermissions { #deleteteampermissions }

Delete the permission for the specified team.

#### DELETE /api/v1/repository/{repository}/permissions/team/{teamname} { #deleteteampermissions-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deleteteampermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team to which the permission applies</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteteampermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteteampermissions-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <access_token>" \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/permissions/team/<teamname>"
```

### listRepoTeamPermissions { #listrepoteampermissions }

List all team permission.

#### GET /api/v1/repository/{repository}/permissions/team/ { #listrepoteampermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listrepoteampermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepoteampermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepoteampermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <access_token>" \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/permissions/team/"
```

### listRepoUserPermissions { #listrepouserpermissions }

List all user permissions.

#### GET /api/v1/repository/{repository}/permissions/user/ { #listrepouserpermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listrepouserpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepouserpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepouserpermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository>/permissions/user/<username>/
```

## policy { #policy }

Policy.

### createOrganizationAutoPrunePolicy { #createorganizationautoprunepolicy }

Creates an auto-prune policy for the organization

#### POST /api/v1/organization/{orgname}/autoprunepolicy/ { #createorganizationautoprunepolicy-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #createorganizationautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationautoprunepolicy-example-command }

```terminal
$ curl -X POST -H "Authorization: Bearer <access_token>" -H "Content-Type: application/json" -d '{"method": "number_of_tags", "value": 10}' http://<quay-server.example.com>/api/v1/organization/<organization_name>/autoprunepolicy/
```

### listOrganizationAutoPrunePolicies { #listorganizationautoprunepolicies }

Lists the auto-prune policies for the organization

#### GET /api/v1/organization/{orgname}/autoprunepolicy/ { #listorganizationautoprunepolicies-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #listorganizationautoprunepolicies-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorganizationautoprunepolicies-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorganizationautoprunepolicies-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/organization/example_org/autoprunepolicy/" \
  -H "Authorization: Bearer <your_access_token>"
```

### getOrganizationAutoPrunePolicy { #getorganizationautoprunepolicy }

Fetches the auto-prune policy for the organization

#### GET /api/v1/organization/{orgname}/autoprunepolicy/{policy_uuid} { #getorganizationautoprunepolicy-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationautoprunepolicy-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <access_token>" http://<quay-server.example.com>/api/v1/organization/<organization_name>/autoprunepolicy/<policy_uuid>
```

### deleteOrganizationAutoPrunePolicy { #deleteorganizationautoprunepolicy }

Deletes the auto-prune policy for the organization

#### DELETE /api/v1/organization/{orgname}/autoprunepolicy/{policy_uuid} { #deleteorganizationautoprunepolicy-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationautoprunepolicy-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/organization/example_org/autoprunepolicy/example_policy_uuid" \
  -H "Authorization: Bearer <your_access_token>"
```

### updateOrganizationAutoPrunePolicy { #updateorganizationautoprunepolicy }

Updates the auto-prune policy for the organization

#### PUT /api/v1/organization/{orgname}/autoprunepolicy/{policy_uuid} { #updateorganizationautoprunepolicy-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #updateorganizationautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateorganizationautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updateorganizationautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorganizationautoprunepolicy-example-command }

```terminal
$ curl -X PUT   -H "Authorization: Bearer <bearer_token>"   -H "Content-Type: application/json"   -d '{
    "method": "creation_date",
    "value": "4d",
    "tagPattern": "^v*",
    "tagPatternMatches": true
  }'   "<quay-server.example.com>/api/v1/organization/<organization_name>/autoprunepolicy/<uuid>"
```

### createRepositoryAutoPrunePolicy { #createrepositoryautoprunepolicy }

Creates an auto-prune policy for the repository

#### POST /api/v1/repository/{repository}/autoprunepolicy/ { #createrepositoryautoprunepolicy-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #createrepositoryautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createrepositoryautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #createrepositoryautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createrepositoryautoprunepolicy-example-command }

```terminal
$ curl -X POST -H "Authorization: Bearer <access_token>" -H "Content-Type: application/json" -d '{"method": "number_of_tags","value": 2}' http://<quay-server.example.com>/api/v1/repository/<organization_name>/<repository_name>/autoprunepolicy/
```

### listRepositoryAutoPrunePolicies { #listrepositoryautoprunepolicies }

Lists the auto-prune policies for the repository

#### GET /api/v1/repository/{repository}/autoprunepolicy/ { #listrepositoryautoprunepolicies-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listrepositoryautoprunepolicies-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepositoryautoprunepolicies-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepositoryautoprunepolicies-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/autoprunepolicy/" \
  -H "Authorization: Bearer <your_access_token>"
```

### getRepositoryAutoPrunePolicy { #getrepositoryautoprunepolicy }

Fetches the auto-prune policy for the repository

#### GET /api/v1/repository/{repository}/autoprunepolicy/{policy_uuid} { #getrepositoryautoprunepolicy-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getrepositoryautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepositoryautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepositoryautoprunepolicy-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/autoprunepolicy/123e4567-e89b-12d3-a456-426614174000" \
  -H "Authorization: Bearer <your_access_token>"
```

### deleteRepositoryAutoPrunePolicy { #deleterepositoryautoprunepolicy }

Deletes the auto-prune policy for the repository

#### DELETE /api/v1/repository/{repository}/autoprunepolicy/{policy_uuid} { #deleterepositoryautoprunepolicy-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deleterepositoryautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleterepositoryautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleterepositoryautoprunepolicy-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/autoprunepolicy/123e4567-e89b-12d3-a456-426614174000" \
  -H "Authorization: Bearer <your_access_token>"
```

### updateRepositoryAutoPrunePolicy { #updaterepositoryautoprunepolicy }

Updates the auto-prune policy for the repository

#### PUT /api/v1/repository/{repository}/autoprunepolicy/{policy_uuid} { #updaterepositoryautoprunepolicy-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #updaterepositoryautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updaterepositoryautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updaterepositoryautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updaterepositoryautoprunepolicy-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "method": "number_of_tags",
    "value": "5",
    "tagPattern": "^test.*",
    "tagPatternMatches": true
  }' \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repo_name>/autoprunepolicy/<uuid>"
```

### createUserAutoPrunePolicy { #createuserautoprunepolicy }

Creates the auto-prune policy for the currently logged in user

#### POST /api/v1/user/autoprunepolicy/ { #createuserautoprunepolicy-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Request body schema (application/json) { #createuserautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #createuserautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createuserautoprunepolicy-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/user/autoprunepolicy/" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "method": "number_of_tags",
    "value": 10,
    "tagPattern": "v*",
    "tagPatternMatches": true
  }'
```

### listUserAutoPrunePolicies { #listuserautoprunepolicies }

Lists the auto-prune policies for the currently logged in user

#### GET /api/v1/user/autoprunepolicy/ { #listuserautoprunepolicies-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Responses { #listuserautoprunepolicies-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listuserautoprunepolicies-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/user/autoprunepolicy/" \
  -H "Authorization: Bearer <your_access_token>"
```

### getUserAutoPrunePolicy { #getuserautoprunepolicy }

Fetches the auto-prune policy for the currently logged in user

#### GET /api/v1/user/autoprunepolicy/{policy_uuid} { #getuserautoprunepolicy-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getuserautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserautoprunepolicy-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/user/autoprunepolicy/{policy_uuid}" \
  -H "Authorization: Bearer <your_access_token>"
```

### deleteUserAutoPrunePolicy { #deleteuserautoprunepolicy }

Deletes the auto-prune policy for the currently logged in user

#### DELETE /api/v1/user/autoprunepolicy/{policy_uuid} { #deleteuserautoprunepolicy-delete }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #deleteuserautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteuserautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteuserautoprunepolicy-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/user/autoprunepolicy/<policy_uuid>" \
  -H "Authorization: Bearer <your_access_token>"
```

### updateUserAutoPrunePolicy { #updateuserautoprunepolicy }

Updates the auto-prune policy for the currently logged in user

#### PUT /api/v1/user/autoprunepolicy/{policy_uuid} { #updateuserautoprunepolicy-put }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #updateuserautoprunepolicy-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>policy_uuid</strong> <em>required</em></td>
  <td>The unique ID of the policy</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateuserautoprunepolicy-request-body-schema }

The policy configuration that is to be applied to the user namespace

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>method</strong><br><br><em>required</em>|The method to use for pruning tags (number_of_tags, creation_date)</td>
  <td>string</td>
  <td><strong>value</strong><br><br><em>required</em>|The value to use for the pruning method (number of tags e.g. 10, time delta e.g. 7d (7 days))</td>
</tr>
<tr>
  <td></td>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Tags only matching this pattern will be pruned</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|Determine whether pruned tags should or should not match the tagPattern</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updateuserautoprunepolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateuserautoprunepolicy-example-command }

```terminal
$ curl -X PUT "https://quay-server.example.com/api/v1/user/autoprunepolicy/<policy_uuid>" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "method": "number_of_tags",
    "value": "10",
    "tagPattern": ".*-old",
    "tagPatternMatches": true
  }'
```

## prototype { #prototype }

Manage default permissions added to repositories.

### updateOrganizationPrototypePermission { #updateorganizationprototypepermission }

Update the role of an existing permission prototype.

#### PUT /api/v1/organization/{orgname}/prototypes/{prototypeid} { #updateorganizationprototypepermission-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #updateorganizationprototypepermission-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>prototypeid</strong> <em>required</em></td>
  <td>The ID of the prototype</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateorganizationprototypepermission-request-body-schema }

Description of a the new prototype role

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>role</strong><br><br><em>optional</em>|Role that should be applied to the permission</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #updateorganizationprototypepermission-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorganizationprototypepermission-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  --data '{
    "role": "write"
  }' \
  https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes/<prototypeid>
```

### deleteOrganizationPrototypePermission { #deleteorganizationprototypepermission }

Delete an existing permission prototype.

#### DELETE /api/v1/organization/{orgname}/prototypes/{prototypeid} { #deleteorganizationprototypepermission-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationprototypepermission-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>prototypeid</strong> <em>required</em></td>
  <td>The ID of the prototype</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationprototypepermission-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationprototypepermission-example-command }

```terminal
curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes/<prototype_id>
```

### createOrganizationPrototypePermission { #createorganizationprototypepermission }

Create a new permission prototype.

#### POST /api/v1/organization/{orgname}/prototypes { #createorganizationprototypepermission-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #createorganizationprototypepermission-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationprototypepermission-request-body-schema }

Description of a new prototype

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>role</strong><br><br><em>required</em>|Role that should be applied to the delegate</td>
  <td>string</td>
  <td><strong>activating_user</strong><br><br><em>optional</em>|Repository creating user to whom the rule should apply</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>delegate</strong><br><br><em>required</em>|Information about the user or team to which the rule grants access</td>
  <td>object</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationprototypepermission-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationprototypepermission-example-command }

```terminal
$ curl -X POST   -H "Authorization: Bearer <bearer_token>"   -H "Content-Type: application/json"   --data '{
    "role": "<admin_read_or_write>",
    "delegate": {
      "name": "<username>",
      "kind": "user"
    },
    "activating_user": {
      "name": "<robot_name>"
    }
  }'   https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes
```

### getOrganizationPrototypePermissions { #getorganizationprototypepermissions }

List the existing prototypes for this organization.

#### GET /api/v1/organization/{orgname}/prototypes { #getorganizationprototypepermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationprototypepermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationprototypepermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationprototypepermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/organization/<organization_name>/prototypes
```

## referrers { #referrers }

List v2 API referrers

### getReferrers { #getreferrers }

List v2 API referrers of an image digest.

#### GET /v2/{organization_name}/{repository_name}/referrers/{digest} { #getreferrers-get }

#### Request body schema (application/json) { #getreferrers-request-body-schema }

Referrers of an image digest.

|      |                             |                                                              |        |
| ---- | --------------------------- | ------------------------------------------------------------ | ------ |
| Type | Name                        | Description                                                  | Schema |
| path | **orgname**   *required*    | The name of the organization                                 | string |
| path | **repository**   *required* | The full path of the repository. e.g. namespace/name         | string |
| path | **referrers**   *required*  | Looks up the OCI referrers of a manifest under a repository. | string |

## repository { #repository }

List, create and manage repositories.

### createRepo { #createrepo }

Create a new repository.

#### POST /api/v1/repository { #createrepo-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:create**)

#### Request body schema (application/json) { #createrepo-request-body-schema }

Description of a new repository

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>repository</strong><br><br><em>required</em>|Repository name</td>
  <td>string</td>
  <td><strong>visibility</strong><br><br><em>required</em>|Visibility which the repository will start with</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>namespace</strong><br><br><em>optional</em>|Namespace in which the repository should be created. If omitted, the username of the caller is used</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>description</strong><br><br><em>required</em>|Markdown encoded description for the repository</td>
  <td>string</td>
  <td><strong>repo_kind</strong><br><br><em>optional</em>|The kind of repository</td>
</tr>
<tr>
  <td></td>
</tr>
</tbody>
</table>


#### Responses { #createrepo-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createrepo-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "repository": "<new_repository_name>",
    "visibility": "<public>",
    "description": "<This is a description of the new repository>."
  }' \
  "https://quay-server.example.com/api/v1/repository"
```

### listRepos { #listrepos }

Fetch the list of repositories visible to the current user under a variety of situations.

#### GET /api/v1/repository { #listrepos-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Query parameters { #listrepos-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>repo_kind</strong> <em>optional</em></td>
  <td>The kind of repositories to return</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>popularity</strong> <em>optional</em></td>
  <td>Whether to include the repository's popularity metric.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>last_modified</strong> <em>optional</em></td>
  <td>Whether to include when the repository was last modified.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>public</strong> <em>required</em></td>
  <td>Adds any repositories visible to the user by virtue of being public</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starred</strong> <em>required</em></td>
  <td>Filters the repositories returned to those starred by the user</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td>Filters the repositories returned to this namespace</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepos-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepos-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  "https://quay-server.example.com/api/v1/repository?public=true&starred=false&namespace=<NAMESPACE>"
```

### changeRepoVisibility { #changerepovisibility }

Change the visibility of a repository.

#### POST /api/v1/repository/{repository}/changevisibility { #changerepovisibility-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #changerepovisibility-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changerepovisibility-request-body-schema }

Change the visibility for the repository.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>visibility</strong><br><br><em>required</em>|Visibility which the repository will start with</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changerepovisibility-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example Command { #changerepovisibility-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
        "visibility": "private"
      }' \
  "https://quay-server.example.com/api/v1/repository/<NAMESPACE>/<REPO_NAME>/changevisibility"
```

### changeRepoState { #changerepostate }

Change the state of a repository.

#### PUT /api/v1/repository/{repository}/changestate { #changerepostate-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #changerepostate-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changerepostate-request-body-schema }

Change the state of the repository.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>state</strong><br><br><em>required</em>|Determines whether pushes are allowed.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changerepostate-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changerepostate-example-command }

### getRepo { #getrepo }

Fetch the specified repository.

#### GET /api/v1/repository/{repository} { #getrepo-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepo-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getrepo-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>includeTags</strong> <em>optional</em></td>
  <td>Whether to include repository tags</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>includeStats</strong> <em>optional</em></td>
  <td>Whether to include action statistics</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getrepo-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepo-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <bearer_token>" "<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>"
```

### updateRepo { #updaterepo }

Update the description in the specified repository.

#### PUT /api/v1/repository/{repository} { #updaterepo-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #updaterepo-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updaterepo-request-body-schema }

Fields which can be updated in a repository.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>description</strong><br><br><em>required</em>|Markdown encoded description for the repository</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #updaterepo-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updaterepo-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "description": "This is an updated description for the repository."
      }' \
  "https://quay-server.example.com/api/v1/repository/<NAMESPACE>/<REPOSITORY>"
```

### deleteRepository { #deleterepository }

Delete a repository.

#### DELETE /api/v1/repository/{repository} { #deleterepository-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deleterepository-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleterepository-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleterepository-example-command }

```terminal
$ curl -X DELETE   -H "Authorization: Bearer <bearer_token>" "<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>"
```

## repositorynotification { #repositorynotification }

List, create and manage repository events/notifications.

### testRepoNotification { #testreponotification }

Queues a test notification for this repository.

#### POST /api/v1/repository/{repository}/notification/{uuid}/test { #testreponotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #testreponotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #testreponotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #testreponotification-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/notification/<uuid>/test
```

### getRepoNotification { #getreponotification }

Get information for the specified notification.

#### GET /api/v1/repository/{repository}/notification/{uuid} { #getreponotification-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getreponotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getreponotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getreponotification-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/notification/<uuid>
```

### deleteRepoNotification { #deletereponotification }

Deletes the specified notification.

#### DELETE /api/v1/repository/{repository}/notification/{uuid} { #deletereponotification-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deletereponotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deletereponotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deletereponotification-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification/<uuid>
```

### resetRepositoryNotificationFailures { #resetrepositorynotificationfailures }

Resets repository notification to 0 failures.

#### POST /api/v1/repository/{repository}/notification/{uuid} { #resetrepositorynotificationfailures-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #resetrepositorynotificationfailures-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>uuid</strong> <em>required</em></td>
  <td>The UUID of the notification</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #resetrepositorynotificationfailures-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #resetrepositorynotificationfailures-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  https://<quay-server.example.com>/api/v1/repository/<repository>/notification/<uuid>
```

### createRepoNotification { #createreponotification }

Create Repo Notification.

#### POST /api/v1/repository/{repository}/notification/ { #createreponotification-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #createreponotification-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createreponotification-request-body-schema }

Information for creating a notification on a repository

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>event</strong><br><br><em>required</em>|The event on which the notification will respond</td>
  <td>string</td>
  <td><strong>method</strong><br><br><em>required</em>|The method of notification (such as email or web callback)</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>config</strong><br><br><em>required</em>|JSON config information for the specific method of notification</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>eventConfig</strong><br><br><em>required</em>|JSON config information for the specific event of notification</td>
  <td>object</td>
  <td><strong>title</strong><br><br><em>optional</em>|The human-readable title of the notification</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createreponotification-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createreponotification-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  --data '{
    "event": "<event>",
    "method": "<method>",
    "config": {
      "<config_key>": "<config_value>"
    },
    "eventConfig": {
      "<eventConfig_key>": "<eventConfig_value>"
    }
  }' \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification/
```

### listRepoNotifications { #listreponotifications }

List the notifications for the specified repository.

#### GET /api/v1/repository/{repository}/notification/ { #listreponotifications-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listreponotifications-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listreponotifications-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listreponotifications-example-command }

```terminal
$ curl -X GET  -H "Authorization: Bearer <bearer_token>"   -H "Accept: application/json"  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/notification
```

## robot { #robot }

Manage user and organization robot accounts.

### getUserRobots { #getuserrobots }

List the available robots for the user.

#### GET /api/v1/user/robots { #getuserrobots-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #getuserrobots-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>If specified, the number of robots to return.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>token</strong> <em>optional</em></td>
  <td>If false, the robot's token is not returned.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>permissions</strong> <em>optional</em></td>
  <td>Whether to include repositories and teams in which the robots have permission.</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getuserrobots-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserrobots-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/user/robots?limit=10&token=false&permissions=true" \
  -H "Authorization: Bearer <your_access_token>"
```

### getOrgRobotPermissions { #getorgrobotpermissions }

Returns the list of repository permissions for the org’s robot.

#### GET /api/v1/organization/{orgname}/robots/{robot_shortname}/permissions { #getorgrobotpermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getorgrobotpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorgrobotpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgrobotpermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://quay-server.example.com/api/v1/organization/<ORGNAME>/robots/<ROBOT_SHORTNAME>/permissions"
```

### regenerateOrgRobotToken { #regenerateorgrobottoken }

Regenerates the token for an organization robot.

#### POST /api/v1/organization/{orgname}/robots/{robot_shortname}/regenerate { #regenerateorgrobottoken-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #regenerateorgrobottoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #regenerateorgrobottoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #regenerateorgrobottoken-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/organization/<orgname>/robots/<robot_shortname>/regenerate"
```

### getUserRobotPermissions { #getuserrobotpermissions }

Returns the list of repository permissions for the user’s robot.

#### GET /api/v1/user/robots/{robot_shortname}/permissions { #getuserrobotpermissions-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getuserrobotpermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserrobotpermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserrobotpermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://quay-server.example.com/api/v1/user/robots/<ROBOT_SHORTNAME>/permissions"
```

### regenerateUserRobotToken { #regenerateuserrobottoken }

Regenerates the token for a user’s robot.

#### POST /api/v1/user/robots/{robot_shortname}/regenerate { #regenerateuserrobottoken-post }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #regenerateuserrobottoken-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #regenerateuserrobottoken-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #regenerateuserrobottoken-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>/regenerate"
```

### getOrgRobot { #getorgrobot }

Returns the organization’s robot with the specified name.

#### GET /api/v1/organization/{orgname}/robots/{robot_shortname} { #getorgrobot-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorgrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorgrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgrobot-example-command }

```terminal
curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://quay-server.example.com/api/v1/organization/<ORGNAME>/robots/<ROBOT_SHORTNAME>"
```

### createOrgRobot { #createorgrobot }

Create a new robot in the organization.

#### PUT /api/v1/organization/{orgname}/robots/{robot_shortname} { #createorgrobot-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #createorgrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorgrobot-request-body-schema }

Optional data for creating a robot

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>description</strong><br><br><em>optional</em>|Optional text description for the robot</td>
  <td>string</td>
  <td><strong>unstructured_metadata</strong><br><br><em>optional</em>|Optional unstructured metadata for the robot</td>
</tr>
<tr>
  <td>object</td>
</tr>
</tbody>
</table>


#### Responses { #createorgrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorgrobot-example-command }

```terminal
$ curl -X PUT   -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_name>"
```

### deleteOrgRobot { #deleteorgrobot }

Delete an existing organization robot.

#### DELETE /api/v1/organization/{orgname}/robots/{robot_shortname} { #deleteorgrobot-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorgrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorgrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorgrobot-example-command }

```terminal
curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/robots/<robot_shortname>"
```

### getOrgRobots { #getorgrobots }

List the organization’s robots.

#### GET /api/v1/organization/{orgname}/robots { #getorgrobots-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorgrobots-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getorgrobots-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>If specified, the number of robots to return.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>token</strong> <em>optional</em></td>
  <td>If false, the robot's token is not returned.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>permissions</strong> <em>optional</em></td>
  <td>Whether to include repositories and teams in which the robots have permission.</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getorgrobots-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgrobots-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/organization/<organization_name>/robots"
```

### getUserRobot { #getuserrobot }

Returns the user’s robot with the specified name.

#### GET /api/v1/user/robots/{robot_shortname} { #getuserrobot-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getuserrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command  { #getuserrobot-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>"
```

### createUserRobot { #createuserrobot }

Create a new user robot with the specified name.

#### PUT /api/v1/user/robots/{robot_shortname} { #createuserrobot-put }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #createuserrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createuserrobot-request-body-schema }

Optional data for creating a robot

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>description</strong><br><br><em>optional</em>|Optional text description for the robot</td>
  <td>string</td>
  <td><strong>unstructured_metadata</strong><br><br><em>optional</em>|Optional unstructured metadata for the robot</td>
</tr>
<tr>
  <td>object</td>
</tr>
</tbody>
</table>


#### Responses { #createuserrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createuserrobot-example-command }

```terminal
$ curl -X PUT   -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/user/robots/<robot_name>" 
```

### deleteUserRobot { #deleteuserrobot }

Delete an existing robot.

#### DELETE /api/v1/user/robots/{robot_shortname} { #deleteuserrobot-delete }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #deleteuserrobot-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>robot_shortname</strong> <em>required</em></td>
  <td>The short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteuserrobot-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteuserrobot-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  "<quay-server.example.com>/api/v1/user/robots/<robot_shortname>"
```

### getOrgRobotFederation  { #getorgrobotfederation }

Manage federation configuration for a robot account within an organization.

#### GET /api/v1/organization/{orgname}/robots/{robot_shortname}/federation { #getorgrobotfederation-get }

Retrieve the federation configuration for the specified organization robot.

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #getorgrobotfederation-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> + <strong>robot_shortname</strong> <em>required</em></td>
  <td>The name of the organization and the short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorgrobotfederation-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


### createOrgRobotFederation  { #createorgrobotfederation }

Create a federation configuration for the specified organization robot.

#### POST /api/v1/organization/{orgname}/robots/{robot_shortname}/federation { #createorgrobotfederation-post }

Create or replace the federation configuration for the specified organization robot.

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #createorgrobotfederation-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> + <strong>robot_shortname</strong> <em>required</em></td>
  <td>The name of the organization and the short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorgrobotfederation-request-body-schema }

Array of federation configuration entries for the robot.

!!! warning

    A create or update request replaces the whole list of federation entries for the robot account. To keep an existing entry, send the entry back in the same request along with the `id` of the entry.

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>id</strong><br><br><em>optional</em>|The stable identifier of an existing federation entry. Pass this field back in a request</td>
  <td>string</td>
  <td><strong>issuer</strong><br><br><em>required</em>|Issuer URL of the external OIDC provider for this federation entry</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>subject</strong><br><br><em>required</em>|Subject (<code>sub</code> claim) of the external OIDC identity authorized for this robot</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>audiences</strong><br><br><em>optional</em>|List of acceptable token audience (<code>aud</code> claim) values for this federation entry. Defaults to <code>["quay"]</code> when omitted.</td>
  <td>array of strings</td>
  <td><strong>api_scopes</strong><br><br><em>optional</em>|Space-separated list of Project Quay management API scopes that a federated workload is allowed to request. Omit for registry-only federation.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


```json title="Example request body"
[
  {
    "issuer": "https://login.microsoftonline.com/<tenant-id>/v2.0",
    "subject": "<user-object-id>"
  }
]
```

#### Responses { #createorgrobotfederation-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorgrobotfederation-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/organization/{orgname}/robots/{robot_shortname}/federation" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '[
    {
      "issuer": "https://keycloak-auth-realm.quayadmin.org/realms/quayrealm",
      "subject": "449e14f8-9eb5-4d59-a63e-b7a77c75f770"
    }
  ]'
```

### deleteOrgRobotFederation { #deleteorgrobotfederation }

Delete the federation configuration for the specified organization robot.

#### DELETE /api/v1/organization/{orgname}/robots/{robot_shortname}/federation { #deleteorgrobotfederation-delete }

Delete the federation configuration for the specified organization robot.

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #deleteorgrobotfederation-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> + <strong>robot_shortname</strong> <em>required</em></td>
  <td>The name of the organization and the short name for the robot, without any user or organization prefix</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorgrobotfederation-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorgrobotfederation-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  "https://quay-server.example.com/api/v1/organization/{orgname}/robots/{robot_shortname}/federation"
```

## search { #search }

Conduct searches against all registry context.

### conductRepoSearch { #conductreposearch }

Get a list of apps and repositories that match the specified query.

#### GET /api/v1/find/repositories { #conductreposearch-get }

\*\*\*Authorizations: \*\*\*

#### Query parameters { #conductreposearch-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>includeUsage</strong> <em>optional</em></td>
  <td>Whether to include usage metadata</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>page</strong> <em>optional</em></td>
  <td>The page.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>query</strong> <em>optional</em></td>
  <td>The search query.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #conductreposearch-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #conductreposearch-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/find/repositories?query=<repo_name>&page=1&includeUsage=true" \
  -H "Authorization: Bearer <bearer_token>"
```

### conductSearch { #conductsearch }

Get a list of entities and resources that match the specified query.

#### GET /api/v1/find/all { #conductsearch-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Query parameters { #conductsearch-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>query</strong> <em>optional</em></td>
  <td>The search query.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #conductsearch-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #conductsearch-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/find/all?query=<mysearchterm>" \
  -H "Authorization: Bearer <bearer_token>"
```

### getMatchingEntities { #getmatchingentities }

Get a list of entities that match the specified prefix.

#### GET /api/v1/entities/{prefix} { #getmatchingentities-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getmatchingentities-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>prefix</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getmatchingentities-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>includeOrgs</strong> <em>optional</em></td>
  <td>Whether to include orgs names.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>includeTeams</strong> <em>optional</em></td>
  <td>Whether to include team names.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>namespace</strong> <em>optional</em></td>
  <td>Namespace to use when querying for org entities.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getmatchingentities-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getmatchingentities-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/entities/<prefix>?includeOrgs=<true_or_false>&includeTeams=<true_or_false>&namespace=<namespace>" \
  -H "Authorization: Bearer <bearer_token>"
```

## secscan { #secscan }

List and manage repository vulnerabilities and other security information.

### getRepoManifestSecurity { #getrepomanifestsecurity }

Get Repo Manifest Security.

#### GET /api/v1/repository/{repository}/manifest/{manifestref}/security { #getrepomanifestsecurity-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getrepomanifestsecurity-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getrepomanifestsecurity-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>vulnerabilities</strong> <em>optional</em></td>
  <td>Include vulnerabilities informations</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getrepomanifestsecurity-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepomanifestsecurity-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  "https://quay-server.example.com/api/v1/repository/<namespace>/<repository>/manifest/<manifest_digest>/security?vulnerabilities=<true_or_false>"
```

## superuser { #superuser }

Superuser API.

### getConfigDump { #getconfigdump }

Returns the full configuration dump of the Quay instance.

#### GET /api/v1/superuser/config { #getconfigdump-get }

Authorizations: oauth2_implicit (super:user)

#### Responses { #getconfigdump-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Response structure { #getconfigdump-response-structure }

The JSON response includes the following top-level keys:

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>.config</td>
  <td>All config.yaml and defaulted parameters used by the Flask app that are part of the defined schema.</td>
  <td>object</td>
</tr>
<tr>
  <td>.warning</td>
  <td>Any parameters from config.yaml or defaults that are not defined in the schema.</td>
  <td>object</td>
</tr>
<tr>
  <td>.env</td>
  <td>All environment variables available to the Flask app.</td>
  <td>object</td>
</tr>
<tr>
  <td>.schema</td>
  <td>The complete config schema (CONFIG_SCHEMA) defining expected keys and types.</td>
  <td>object</td>
</tr>
</tbody>
</table>


#### Example command { #getconfigdump-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <bearer_token>"
"https://<quay-server.example.com>/api/v1/superuser/config" | jq -r .config
```

### createInstallUser { #createinstalluser }

Creates a new user.

#### POST /api/v1/superuser/users/ { #createinstalluser-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Request body schema (application/json) { #createinstalluser-request-body-schema }

Data for creating a user

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>username</strong><br><br><em>required</em>|The username of the user being created</td>
  <td>string</td>
  <td><strong>email</strong><br><br><em>optional</em>|The email address of the user being created</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createinstalluser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createinstalluser-example-command }

```terminal
$ curl -X POST -H "Authorization: Bearer <bearer_token>" -H "Content-Type: application/json" -d '{
  "username": "newuser",
  "email": "newuser@example.com"
}' "https://<quay-server.example.com>/api/v1/superuser/users/"
```

### changeInstallUser { #changeinstalluser }

Updates information about the specified user.

#### PUT /api/v1/superuser/users/{username} { #changeinstalluser-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeinstalluser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td>The username of the user being managed</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeinstalluser-request-body-schema }

Description of updates for a user

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>password</strong><br><br><em>optional</em>|The new password for the user</td>
  <td>string</td>
  <td><strong>email</strong><br><br><em>optional</em>|The new e-mail address for the user</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>enabled</strong><br><br><em>optional</em>|Whether the user is enabled</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #changeinstalluser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeinstalluser-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/superuser/users/<username>" \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "password": "<new_password>",
    "email": "<updated-email@example.com>",
    "enabled": true
  }'
```

### deleteInstallUser { #deleteinstalluser }

Deletes a user.

#### DELETE /api/v1/superuser/users/{username} { #deleteinstalluser-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Request body schema (application/json) { #deleteinstalluser-request-body-schema }

Data for deleting a user

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>username</strong><br><br><em>required</em>|The username of the user being deleted</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteinstalluser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteinstalluser-example-command }

```terminal
$ curl -X DELETE -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/superuser/users/{username}"
```

### listAllUsers { #listallusers }

Returns a list of all users in the system.

#### GET /api/v1/superuser/users/ { #listallusers-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Query parameters { #listallusers-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>Limit to the number of results to return per page. Max 100.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>disabled</strong> <em>optional</em></td>
  <td>If false, only enabled users will be returned.</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #listallusers-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listallusers-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/superuser/users/"
```

### listAllLogs { #listalllogs }

List the usage logs for the current system.

#### GET /api/v1/superuser/logs { #listalllogs-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Query parameters { #listalllogs-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>page</strong> <em>optional</em></td>
  <td>The page number for the logs</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>endtime</strong> <em>optional</em></td>
  <td>Latest time to which to get logs (%m/%d/%Y %Z)</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>starttime</strong> <em>optional</em></td>
  <td>Earliest time from which to get logs (%m/%d/%Y %Z)</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listalllogs-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listalllogs-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/logs?starttime=<start_time>&endtime=<end_time>&page=<page_number>&next_page=<next_page_token>"
```

### listAllOrganizations { #listallorganizations }

List the organizations for the current system.

#### GET /api/v1/superuser/organizations { #listallorganizations-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Query parameters { #listallorganizations-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td>name required</td>
  <td>The name of the organization being managed</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listallorganizations-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listallorganizations-example-command }

```terminal
$ curl -X GET -H "Authorization: Bearer <bearer_token>" "https://<quay-server.example.com>/api/v1/superuser/organizations/"
```

### createServiceKey { #createservicekey }

Create Service Key.

#### POST /api/v1/superuser/keys { #createservicekey-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Request body schema (application/json) { #createservicekey-request-body-schema }

Description of creation of a service key

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>service</strong><br><br><em>required</em>|The service authenticating with this key</td>
  <td>string</td>
  <td><strong>name</strong><br><br><em>optional</em>|The friendly name of a service key</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>metadata</strong><br><br><em>optional</em>|The key/value pairs of this key's metadata</td>
  <td>object</td>
</tr>
<tr>
  <td><strong>notes</strong><br><br><em>optional</em>|If specified, the extra notes for the key</td>
  <td>string</td>
  <td><strong>expiration</strong><br><br><em>required</em>|The expiration date as a unix timestamp</td>
</tr>
<tr>
  <td></td>
</tr>
</tbody>
</table>


#### Responses { #createservicekey-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createservicekey-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "service": "<service_name>",
        "expiration": <unix_timestamp>
      }' \
  "<quay_server>/api/v1/superuser/keys"
```

### listServiceKeys { #listservicekeys }

List Service Keys.

#### GET /api/v1/superuser/keys { #listservicekeys-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Responses { #listservicekeys-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listservicekeys-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/keys"
```

### listAllAppTokens { #listallapptokens }

Returns a list of all app specific tokens in the system.

```
This endpoint is for system-wide auditing by superusers and global read-only superusers.
```

#### GET /api/v1/superuser/apptokens { #listallapptokens-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Query parameters { #listallapptokens-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>expiring</strong> <em>optional</em></td>
  <td>If true, only returns those tokens expiring soon</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #listallapptokens-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listallapptokens-example-command }

```terminal title="Example: List all app-specific tokens"
$ curl -X GET \
  "https://quay-server.example.com/api/v1/superuser/apptokens" \
  -H "Authorization: Bearer <superuser_access_token>" \
  -H "Accept: application/json"
```

```terminal title="Example: List app-specific tokens expiring soon"
$ curl -X GET \
  "https://quay-server.example.com/api/v1/superuser/apptokens?expiring=true" \
  -H "Authorization: Bearer <superuser_access_token>" \
  -H "Accept: application/json"
```

### changeUserQuotaSuperUser { #changeuserquotasuperuser }

Change User Quota Super User.

#### PUT /api/v1/superuser/organization/{namespace}/quota/{quota_id} { #changeuserquotasuperuser-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeuserquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeuserquotasuperuser-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>optional</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #changeuserquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeuserquotasuperuser-example-command }

```terminal
$ curl -X PUT "https://quay-server.example.com/api/v1/superuser/organization/<namespace>/quota/<quota_id>" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
    "limit_bytes": <NEW_QUOTA_LIMIT>
  }'
```

### deleteUserQuotaSuperUser { #deleteuserquotasuperuser }

Delete User Quota Super User.

#### DELETE /api/v1/superuser/organization/{namespace}/quota/{quota_id} { #deleteuserquotasuperuser-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteuserquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteuserquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteuserquotasuperuser-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/superuser/organization/<namespace>/quota/<quota_id>" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### createUserQuotaSuperUser { #createuserquotasuperuser }

Create User Quota Super User.

#### POST /api/v1/superuser/organization/{namespace}/quota { #createuserquotasuperuser-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #createuserquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createuserquotasuperuser-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>required</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #createuserquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createuserquotasuperuser-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/superuser/organization/<namespace>/quota" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
    "limit_bytes": 10737418240
  }'
```

### listUserQuotaSuperUser { #listuserquotasuperuser }

List User Quota Super User.

#### GET /api/v1/superuser/organization/{namespace}/quota { #listuserquotasuperuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #listuserquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listuserquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listuserquotasuperuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/superuser/organization/<namespace>/quota" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### changeOrganizationQuotaSuperUser { #changeorganizationquotasuperuser }

Change Organization Quota Super User.

#### PUT /api/v1/superuser/users/{namespace}/quota/{quota_id} { #changeorganizationquotasuperuser-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeorganizationquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeorganizationquotasuperuser-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>optional</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #changeorganizationquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeorganizationquotasuperuser-example-command }

```terminal
$ curl -X PUT "https://quay-server.example.com/api/v1/superuser/users/<username>/quota/<quota_id>" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
    "limit_bytes": <NEW_QUOTA_LIMIT>
  }'
```

### deleteOrganizationQuotaSuperUser { #deleteorganizationquotasuperuser }

Delete Organization Quota Super User.

#### DELETE /api/v1/superuser/users/{namespace}/quota/{quota_id} { #deleteorganizationquotasuperuser-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteorganizationquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>quota_id</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationquotasuperuser-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/superuser/users/<username>/quota/<quota_id>" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### createOrganizationQuotaSuperUser { #createorganizationquotasuperuser }

Create Organization Quota Super User.

#### POST /api/v1/superuser/users/{namespace}/quota { #createorganizationquotasuperuser-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #createorganizationquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #createorganizationquotasuperuser-request-body-schema }

Description of a new organization quota

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>limit_bytes</strong><br><br><em>optional</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #createorganizationquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorganizationquotasuperuser-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/superuser/users/<username>/quota" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
        "limit_bytes": <QUOTA_LIMIT>
      }'
```

### listOrganizationQuotaSuperUser { #listorganizationquotasuperuser }

List Organization Quota Super User.

#### GET /api/v1/superuser/users/{namespace}/quota { #listorganizationquotasuperuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #listorganizationquotasuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listorganizationquotasuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorganizationquotasuperuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/superuser/users/<username>/quota" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### changeOrganization { #changeorganization }

Updates information about the specified organization.

#### PUT /api/v1/superuser/organizations/{name} { #changeorganization-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #changeorganization-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>name</strong> <em>required</em></td>
  <td>The name of the organization being managed</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changeorganization-request-body-schema }

Description of updates for an existing organization

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>optional</em>|The new name for the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #changeorganization-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changeorganization-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "name": "<new_organization_name>"
      }' \
  "https://<quay_server>/api/v1/superuser/organizations/<organization_name>"
```

### deleteOrganization { #deleteorganization }

Deletes the specified organization.

#### DELETE /api/v1/superuser/organizations/{name} { #deleteorganization-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteorganization-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>name</strong> <em>required</em></td>
  <td>The name of the organizaton being managed</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganization-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganization-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/organizations/<organization_name>"
```

### approveServiceKey { #approveservicekey }

Approve Service Key.

#### POST /api/v1/superuser/approvedkeys/{kid} { #approveservicekey-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #approveservicekey-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>kid</strong> <em>required</em></td>
  <td>The unique identifier for a service key</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #approveservicekey-request-body-schema }

Information for approving service keys

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>notes</strong><br><br><em>optional</em>|Optional approval notes</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #approveservicekey-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #approveservicekey-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "notes": "<approval_notes>"
      }' \
  "https://<quay_server>/api/v1/superuser/approvedkeys/<kid>"
```

### deleteServiceKey { #deleteservicekey }

Delete Service Key.

#### DELETE /api/v1/superuser/keys/{kid} { #deleteservicekey-delete }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #deleteservicekey-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>kid</strong> <em>required</em></td>
  <td>The unique identifier for a service key</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteservicekey-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteservicekey-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/keys/<kid>"
```

### updateServiceKey { #updateservicekey }

Update Service Key.

#### PUT /api/v1/superuser/keys/{kid} { #updateservicekey-put }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #updateservicekey-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>kid</strong> <em>required</em></td>
  <td>The unique identifier for a service key</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateservicekey-request-body-schema }

Description of updates for a service key

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>name</strong><br><br><em>optional</em>|The friendly name of a service key</td>
  <td>string</td>
  <td><strong>metadata</strong><br><br><em>optional</em>|The key/value pairs of this key's metadata</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>expiration</strong><br><br><em>optional</em>|The expiration date as a unix timestamp</td>
  <td></td>
</tr>
</tbody>
</table>


#### Responses { #updateservicekey-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateservicekey-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "name": "<service_key_name>",
        "metadata": {"<key>": "<value>"},
        "expiration": <unix_timestamp>
      }' \
  "https://<quay_server>/api/v1/superuser/keys/<kid>"
```

### getServiceKey { #getservicekey }

Get Service Key.

#### GET /api/v1/superuser/keys/{kid} { #getservicekey-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #getservicekey-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>kid</strong> <em>required</em></td>
  <td>The unique identifier for a service key</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getservicekey-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getservicekey-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/keys/<kid>"
```

### getRepoBuildStatusSuperUser { #getrepobuildstatussuperuser }

Return the status for the builds specified by the build uuids.

#### GET /api/v1/superuser/{build_uuid}/status { #getrepobuildstatussuperuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #getrepobuildstatussuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuildstatussuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepobuildstatussuperuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/superuser/<build_uuid>/status" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### getRepoBuildSuperUser { #getrepobuildsuperuser }

Returns information about a build.

#### GET /api/v1/superuser/{build_uuid}/build { #getrepobuildsuperuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #getrepobuildsuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuildsuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepobuildsuperuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/superuser/<build_uuid>/build" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### getRepoBuildLogsSuperUser { #getrepobuildlogssuperuser }

Return the build logs for the build specified by the build uuid.

#### GET /api/v1/superuser/{build_uuid}/logs { #getrepobuildlogssuperuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #getrepobuildlogssuperuser-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>build_uuid</strong> <em>required</em></td>
  <td>The UUID of the build</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getrepobuildlogssuperuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepobuildlogssuperuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/superuser/<build_uuid>/logs" \
  -H "Authorization: Bearer <ACCESS_TOKEN>"
```

### getRegistrySize { #getregistrysize }

Get Registry Size.

#### GET /api/v1/superuser/registrysize/  { #getregistrysize-get }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #getregistrysize-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


Description of a image registry size

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>*size_bytes**<br><br><em>optional</em>|Number of bytes the organization is allowed</td>
  <td>integer</td>
  <td><strong>last_ran</strong></td>
</tr>
<tr>
  <td></td>
  <td>integer</td>
  <td><strong>queued</strong></td>
</tr>
<tr>
  <td></td>
  <td>boolean</td>
  <td><strong>running</strong></td>
</tr>
<tr>
  <td></td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getregistrysize-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>CREATED</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getregistrysize-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  "https://<quay_server>/api/v1/superuser/registrysize/"
```

### postRegistrySize { #postregistrysize }

Post Registry Size.

#### POST /api/v1/superuser/registrysize/  { #postregistrysize-post }

\*\*Authorizations: \*\*oauth2_implicit (**super:user**)

#### Path parameters { #postregistrysize-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>namespace</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #postregistrysize-request-body-schema }

Description of a image registry size

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>last_ran</strong></td>
  <td></td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>queued</strong></td>
  <td></td>
  <td>boolean</td>
</tr>
<tr>
  <td><strong>running</strong></td>
  <td></td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #postregistrysize-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>CREATED</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #postregistrysize-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/superuser/registrysize/" \
  -H "Authorization: Bearer <ACCESS_TOKEN>" \
  -H "Content-Type: application/json" \
  -d '{
    "namespace": "<namespace>",
    "last_ran": 1700000000,
    "queued": true,
    "running": false
  }'
```

### getSuperUserRepositoryMirrorHealth { #getsuperuserrepositorymirrorhealth }

Return a global repository mirror health summary for superusers.

#### GET /api/v1/superuser/mirror/health { #getsuperuserrepositorymirrorhealth-get }

**Authorizations:** oauth2_implicit (**super:user**)

Returns HTTP `200` when mirroring is healthy and HTTP `503` when unhealthy.

This endpoint requires a fresh login. A validated OAuth or SSO token satisfies the check. A password-based browser session must be within `FRESH_LOGIN_TIMEOUT` (default: `10m`).

The response is a cluster-wide summary without repository-identifying issue samples. For namespace-scoped details, use `GET /api/v1/repository/mirror/health?namespace=<orgname>&detailed=true`. See [getRepositoryMirrorHealth](#getrepositorymirrorhealth).

#### Responses { #getsuperuserrepositorymirrorhealth-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Mirroring is healthy</td>
  <td>object</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>503</td>
  <td>Mirroring is unhealthy</td>
  <td>object</td>
</tr>
</tbody>
</table>


#### Example command { #getsuperuserrepositorymirrorhealth-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/superuser/mirror/health" \
     -H "Authorization: Bearer <access_token>"
```

Substitute an OAuth access token that includes the `super:user` scope, or use a fresh superuser login session.

```json title="Example output"
{
  "healthy": true,
  "workers": {
    "active": 1,
    "configured": 1,
    "status": "healthy"
  },
  "repositories": {
    "total": 0,
    "syncing": 0,
    "completed": 0,
    "failed": 0,
    "never_run": 0
  },
  "tags_pending": 0,
  "last_check": "2026-07-16T20:11:17.064697Z",
  "issues": []
}
```

## tag { #tag }

Manage the tags of a repository.

### restoreTag { #restoretag }

Restores a repository tag back to a previous image in the repository.

#### POST /api/v1/repository/{repository}/tag/{tag}/restore { #restoretag-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #restoretag-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>tag</strong> <em>required</em></td>
  <td>The name of the tag</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #restoretag-request-body-schema }

Restores a tag to a specific image

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>manifest_digest</strong><br><br><em>required</em>|If specified, the manifest digest that should be used</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #restoretag-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #restoretag-example-command }

```terminal
$ curl -X POST \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  --data '{
    "manifest_digest": <manifest_digest>
  }' \
  quay-server.example.com/api/v1/repository/quayadmin/busybox/tag/test/restore
```

### changeTag { #changetag }

Change which image a tag points to or create a new tag.

#### PUT /api/v1/repository/{repository}/tag/{tag} { #changetag-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #changetag-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>tag</strong> <em>required</em></td>
  <td>The name of the tag</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #changetag-request-body-schema }

Makes changes to a specific tag

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>manifest_digest</strong><br><br><em>optional</em>|(If specified) The manifest digest to which the tag should point</td>
  <td></td>
  <td><strong>expiration</strong><br><br><em>optional</em>|(If specified) The expiration for the image</td>
</tr>
<tr>
  <td></td>
  <td><strong>immutable</strong><br><br><em>optional</em>|(If specified) Whether the tag should be immutable. Write permission required to set, admin permission required to unset.</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #changetag-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #changetag-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Content-Type: application/json" \
  --data '{
    "manifest_digest": "<manifest_digest>"
    "immutable": true
  }' \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/<tag>
```

### deleteFullTag { #deletefulltag }

Delete the specified repository tag.

#### DELETE /api/v1/repository/{repository}/tag/{tag} { #deletefulltag-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:write**)

#### Path parameters { #deletefulltag-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>tag</strong> <em>required</em></td>
  <td>The name of the tag</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deletefulltag-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deletefulltag-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/repository/<namespace>/<repo_name>/tag/<tag_name>" \
  -H "Authorization: Bearer <your_access_token>"
```

### listRepoTags { #listrepotags }

List Repo Tags.

#### GET /api/v1/repository/{repository}/tag/ { #listrepotags-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #listrepotags-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listrepotags-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>onlyActiveTags</strong> <em>optional</em></td>
  <td>Filter to only active tags.</td>
  <td>boolean</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>page</strong> <em>optional</em></td>
  <td>Page index for the results. Default 1.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>Limit to the number of results to return per page. Max 100.</td>
  <td>integer</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>filter_tag_name</strong> <em>optional</em></td>
  <td>Syntax: &lt;op&gt;:&lt;name&gt; Filters the tag names based on the operation.&lt;op&gt; can be 'like' or 'eq'.</td>
  <td>string</td>
</tr>
<tr>
  <td>query</td>
  <td><strong>specificTag</strong> <em>optional</em></td>
  <td>Filters the tags to the specific tag.</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listrepotags-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepotags-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <bearer_token>" \
  -H "Accept: application/json" \
  https://<quay-server.example.com>/api/v1/repository/<namespace>/<repository_name>/tag/
```

### getTagPullStatistics { #gettagpullstatistics }

Get pull statistics for a specific tag.

#### GET /api/v1/repository/{repository}/tag/{tag}/pull_statistics { #gettagpullstatistics-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #gettagpullstatistics-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>tag</strong> <em>required</em></td>
  <td>The name of the tag</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #gettagpullstatistics-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #gettagpullstatistics-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/<organization>/<repository>/tag/<tag>/pull_statistics" -H "Authorization: <bearer_token>"   -H "Accept: application/json"
```

### getManifestPullStatistics { #getmanifestpullstatistics }

Get pull statistics for a specific manifest.

#### GET /api/v1/repository/{repository}/manifest/{manifestref}/pull_statistics { #getmanifestpullstatistics-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Path parameters { #getmanifestpullstatistics-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>manifestref</strong> <em>required</em></td>
  <td>The digest of the manifest</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getmanifestpullstatistics-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getmanifestpullstatistics-example-command }

```terminal
curl -X GET \
  "https://<quay-server.example.com>/api/v1/repository/<organization>/<repository>/manifest/sha256:<manifest>/pull_statistics" \
  -H "Authorization: <bearer_token>" \
  -H "Accept: application/json"
```

## immutability_policy { #immutability-policy }

Immutability policy.

### createOrgImmutabilityPolicy { #createorgimmutabilitypolicy }

Create Org Immutability Policy.

#### POST /api/v1/organization/{orgname}/immutabilitypolicy/ { #createorgimmutabilitypolicy-post }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Request body schema (application/json) { #createorgimmutabilitypolicy-request-body-schema }

The immutability policy configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Regex pattern to match tag names</td>
  <td>string</td>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|If true, matching tags are immutable. If false, non-matching tags are immutable.</td>
</tr>
<tr>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #createorgimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createorgimmutabilitypolicy-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/organization/<orgname>/immutabilitypolicy/" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"tagPattern": ".*", "tagPatternMatches": true}'
```

### createRepositoryImmutabilityPolicy { #createrepositoryimmutabilitypolicy }

Create Repository Immutability Policy.

#### POST /api/v1/repository/{repository}/immutabilitypolicy/ { #createrepositoryimmutabilitypolicy-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Request body schema (application/json) { #createrepositoryimmutabilitypolicy-request-body-schema }

The immutability policy configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Regex pattern to match tag names</td>
  <td>string</td>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|If true, matching tags are immutable. If false, non-matching tags are immutable.</td>
</tr>
<tr>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #createrepositoryimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createrepositoryimmutabilitypolicy-example-command }

```terminal
$ curl -X POST "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/immutabilitypolicy/" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"tagPattern": ".*", "tagPatternMatches": true}'
```

### deleteOrgImmutabilityPolicy { #deleteorgimmutabilitypolicy }

Delete Org Immutability Policy.

#### DELETE /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid} { #deleteorgimmutabilitypolicy-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #deleteorgimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorgimmutabilitypolicy-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/organization/<orgname>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>"
```

### deleteRepositoryImmutabilityPolicy { #deleterepositoryimmutabilitypolicy }

Delete Repository Immutability Policy.

#### DELETE /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid} { #deleterepositoryimmutabilitypolicy-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Responses { #deleterepositoryimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleterepositoryimmutabilitypolicy-example-command }

```terminal
$ curl -X DELETE "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>"
```

### getOrgImmutabilityPolicy { #getorgimmutabilitypolicy }

Get Org Immutability Policy.

#### GET /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid} { #getorgimmutabilitypolicy-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #getorgimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorgimmutabilitypolicy-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>"
```

### getRepositoryImmutabilityPolicy { #getrepositoryimmutabilitypolicy }

Get Repository Immutability Policy.

#### GET /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid} { #getrepositoryimmutabilitypolicy-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Responses { #getrepositoryimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getrepositoryimmutabilitypolicy-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>"
```

### listOrgImmutabilityPolicies { #listorgimmutabilitypolicies }

List Org Immutability Policies.

#### GET /api/v1/organization/{orgname}/immutabilitypolicy/ { #listorgimmutabilitypolicies-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Responses { #listorgimmutabilitypolicies-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listorgimmutabilitypolicies-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/organization/<orgname>/immutabilitypolicy/" \
  -H "Authorization: Bearer <access_token>"
```

### listRepositoryImmutabilityPolicies { #listrepositoryimmutabilitypolicies }

List Repository Immutability Policies.

#### GET /api/v1/repository/{repository}/immutabilitypolicy/ { #listrepositoryimmutabilitypolicies-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Responses { #listrepositoryimmutabilitypolicies-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listrepositoryimmutabilitypolicies-example-command }

```terminal
$ curl -X GET "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/immutabilitypolicy/" \
  -H "Authorization: Bearer <access_token>"
```

### updateOrgImmutabilityPolicy { #updateorgimmutabilitypolicy }

Update Org Immutability Policy.

#### PUT /api/v1/organization/{orgname}/immutabilitypolicy/{policy_uuid} { #updateorgimmutabilitypolicy-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Request body schema (application/json) { #updateorgimmutabilitypolicy-request-body-schema }

The immutability policy configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Regex pattern to match tag names</td>
  <td>string</td>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|If true, matching tags are immutable. If false, non-matching tags are immutable.</td>
</tr>
<tr>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updateorgimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorgimmutabilitypolicy-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/organization/<orgname>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"tagPattern": ".*", "tagPatternMatches": true}'
```

### updateRepositoryImmutabilityPolicy { #updaterepositoryimmutabilitypolicy }

Update Repository Immutability Policy.

#### PUT /api/v1/repository/{repository}/immutabilitypolicy/{policy_uuid} { #updaterepositoryimmutabilitypolicy-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Request body schema (application/json) { #updaterepositoryimmutabilitypolicy-request-body-schema }

The immutability policy configuration

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>tagPattern</strong><br><br><em>optional</em>|Regex pattern to match tag names</td>
  <td>string</td>
  <td><strong>tagPatternMatches</strong><br><br><em>optional</em>|If true, matching tags are immutable. If false, non-matching tags are immutable.</td>
</tr>
<tr>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updaterepositoryimmutabilitypolicy-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updaterepositoryimmutabilitypolicy-example-command }

```terminal
$ curl -X PUT "https://<quay-server.example.com>/api/v1/repository/<namespace>/<repo>/immutabilitypolicy/<policy_uuid>" \
  -H "Authorization: Bearer <access_token>" \
  -H "Content-Type: application/json" \
  -d '{"tagPattern": ".*", "tagPatternMatches": true}'
```

## team { #team }

Create, list and manage an organization’s teams.

### getOrganizationTeamPermissions { #getorganizationteampermissions }

Returns the list of repository permissions for the org’s team.

#### GET /api/v1/organization/{orgname}/team/{teamname}/permissions { #getorganizationteampermissions-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getorganizationteampermissions-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationteampermissions-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationteampermissions-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/permissions"
```

### updateOrganizationTeamMember { #updateorganizationteammember }

Adds or invites a member to an existing team.

#### PUT /api/v1/organization/{orgname}/team/{teamname}/members/{membername} { #updateorganizationteammember-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #updateorganizationteammember-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>membername</strong> <em>required</em></td>
  <td>The username of the team member</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #updateorganizationteammember-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorganizationteammember-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members/<member_name>"
```

### deleteOrganizationTeamMember { #deleteorganizationteammember }

Delete a member of a team.

```
If the user is merely invited to join the team, then the invite is removed instead.
```

#### DELETE /api/v1/organization/{orgname}/team/{teamname}/members/{membername} { #deleteorganizationteammember-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationteammember-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>membername</strong> <em>required</em></td>
  <td>The username of the team member</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationteammember-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationteammember-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members/<member_name>"
```

### getOrganizationTeamMembers { #getorganizationteammembers }

Retrieve the list of members for the specified team.

#### GET /api/v1/organization/{orgname}/team/{teamname}/members { #getorganizationteammembers-get }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #getorganizationteammembers-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #getorganizationteammembers-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>includePending</strong> <em>optional</em></td>
  <td>Whether to include pending members</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #getorganizationteammembers-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getorganizationteammembers-example-command }

```terminal
$ curl -X GET \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/members"
```

### inviteTeamMemberEmail { #inviteteammemberemail }

Invites an email address to an existing team.

#### PUT /api/v1/organization/{orgname}/team/{teamname}/invite/{email} { #inviteteammemberemail-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #inviteteammemberemail-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>email</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #inviteteammemberemail-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #inviteteammemberemail-example-command }

```terminal
$ curl -X PUT \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/invite/<email>"
```

### deleteTeamMemberEmailInvite { #deleteteammemberemailinvite }

Delete an invite of an email address to join a team.

#### DELETE /api/v1/organization/{orgname}/team/{teamname}/invite/{email} { #deleteteammemberemailinvite-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteteammemberemailinvite-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>email</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteteammemberemailinvite-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteteammemberemailinvite-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>/invite/<email>"
```

### updateOrganizationTeam { #updateorganizationteam }

Update the org-wide permission for the specified team.

!!! note

    This API is also used to create a team.

#### PUT /api/v1/organization/{orgname}/team/{teamname} { #updateorganizationteam-put }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #updateorganizationteam-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updateorganizationteam-request-body-schema }

Description of a team

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>role</strong><br><br><em>required</em>|Org wide permissions that should apply to the team</td>
  <td>string</td>
  <td><strong>description</strong><br><br><em>optional</em>|Markdown description for the team</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #updateorganizationteam-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updateorganizationteam-example-command }

```terminal
$ curl -k -X PUT -H 'Accept: application/json' -H 'Content-Type: application/json' -H "Authorization: Bearer <bearer_token>"  --data '{"role": "creator"}' https://<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>
```

### deleteOrganizationTeam { #deleteorganizationteam }

Delete the specified team.

#### DELETE /api/v1/organization/{orgname}/team/{teamname} { #deleteorganizationteam-delete }

\*\*Authorizations: \*\*oauth2_implicit (**org:admin**)

#### Path parameters { #deleteorganizationteam-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>teamname</strong> <em>required</em></td>
  <td>The name of the team</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>orgname</strong> <em>required</em></td>
  <td>The name of the organization</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deleteorganizationteam-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deleteorganizationteam-example-command }

```terminal
$ curl -X DELETE \
  -H "Authorization: Bearer <your_access_token>" \
  "<quay-server.example.com>/api/v1/organization/<organization_name>/team/<team_name>"
```

## trigger { #trigger }

Create, list and manage build triggers.

### activateBuildTrigger { #activatebuildtrigger }

Activate the specified build trigger.

#### POST /api/v1/repository/{repository}/trigger/{trigger_uuid}/activate { #activatebuildtrigger-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #activatebuildtrigger-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #activatebuildtrigger-request-body-schema }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>config</strong><br><br><em>required</em>|Arbitrary json.</td>
  <td>object</td>
  <td><strong>pull_robot</strong><br><br><em>optional</em>|The name of the robot that will be used to pull images.</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #activatebuildtrigger-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #activatebuildtrigger-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid/activate" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "config": {
      "branch": "main"
    },
    "pull_robot": "example+robot"
  }'
```

### listTriggerRecentBuilds { #listtriggerrecentbuilds }

List the builds started by the specified trigger.

#### GET /api/v1/repository/{repository}/trigger/{trigger_uuid}/builds { #listtriggerrecentbuilds-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listtriggerrecentbuilds-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Query parameters { #listtriggerrecentbuilds-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>limit</strong> <em>optional</em></td>
  <td>The maximum number of builds to return</td>
  <td>integer</td>
</tr>
</tbody>
</table>


#### Responses { #listtriggerrecentbuilds-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listtriggerrecentbuilds-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid/builds?limit=10" \
  -H "Authorization: Bearer <your_access_token>"
```

### manuallyStartBuildTrigger { #manuallystartbuildtrigger }

Manually start a build from the specified trigger.

#### POST /api/v1/repository/{repository}/trigger/{trigger_uuid}/start { #manuallystartbuildtrigger-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #manuallystartbuildtrigger-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #manuallystartbuildtrigger-request-body-schema }

Optional run parameters for activating the build trigger

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>branch_name</strong><br><br><em>optional</em>|(SCM only) If specified, the name of the branch to build.</td>
  <td>string</td>
  <td><strong>commit_sha</strong><br><br><em>optional</em>|(Custom Only) If specified, the ref/SHA1 used to checkout a git repository.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>refs</strong><br><br><em>optional</em>|(SCM Only) If specified, the ref to build.</td>
  <td></td>
</tr>
</tbody>
</table>


#### Responses { #manuallystartbuildtrigger-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #manuallystartbuildtrigger-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid/start" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{
    "branch_name": "main",
    "commit_sha": "abcdef1234567890",
    "refs": "refs/heads/main"
  }'
```

### getBuildTrigger { #getbuildtrigger }

Get information for the specified build trigger.

#### GET /api/v1/repository/{repository}/trigger/{trigger_uuid} { #getbuildtrigger-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #getbuildtrigger-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getbuildtrigger-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getbuildtrigger-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid" \
  -H "Authorization: Bearer <your_access_token>"
```

### updateBuildTrigger { #updatebuildtrigger }

Updates the specified build trigger.

#### PUT /api/v1/repository/{repository}/trigger/{trigger_uuid} { #updatebuildtrigger-put }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #updatebuildtrigger-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Request body schema (application/json) { #updatebuildtrigger-request-body-schema }

Options for updating a build trigger

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>enabled</strong><br><br><em>required</em>|Whether the build trigger is enabled</td>
  <td>boolean</td>
</tr>
</tbody>
</table>


#### Responses { #updatebuildtrigger-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #updatebuildtrigger-example-command }

```terminal
$ curl -X PUT "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{"enabled": true}'
```

### deleteBuildTrigger { #deletebuildtrigger }

Delete the specified build trigger.

#### DELETE /api/v1/repository/{repository}/trigger/{trigger_uuid} { #deletebuildtrigger-delete }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #deletebuildtrigger-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>trigger_uuid</strong> <em>required</em></td>
  <td>The UUID of the build trigger</td>
  <td>string</td>
</tr>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deletebuildtrigger-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deletebuildtrigger-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/example-trigger-uuid" \
  -H "Authorization: Bearer <your_access_token>"
```

### listBuildTriggers { #listbuildtriggers }

List the triggers for the specified repository.

#### GET /api/v1/repository/{repository}/trigger/ { #listbuildtriggers-get }

\*\*Authorizations: \*\*oauth2_implicit (**repo:admin**)

#### Path parameters { #listbuildtriggers-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #listbuildtriggers-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #listbuildtriggers-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/repository/example_namespace/example_repo/trigger/" \
  -H "Authorization: Bearer <your_access_token>"
```

## user { #user }

Manage the current user.

### createStar { #createstar }

Star a repository.

#### POST /api/v1/user/starred { #createstar-post }

\*\*Authorizations: \*\*oauth2_implicit (**repo:read**)

#### Request body schema (application/json) { #createstar-request-body-schema }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>namespace</strong><br><br><em>required</em>|Namespace in which the repository belongs</td>
  <td>string</td>
  <td><strong>repository</strong><br><br><em>required</em>|Repository name</td>
</tr>
<tr>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #createstar-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>201</td>
  <td>Successful creation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #createstar-example-command }

```terminal
$ curl -X POST "https://quay-server.example.com/api/v1/user/starred" \
  -H "Authorization: Bearer <your_access_token>" \
  -H "Content-Type: application/json" \
  -d '{
        "namespace": "<namespace>",
        "repository": "<repository_name>"
      }'
```

### listStarredRepos { #liststarredrepos }

List all starred repositories.

#### GET /api/v1/user/starred { #liststarredrepos-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Query parameters { #liststarredrepos-query-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>query</td>
  <td><strong>next_page</strong> <em>optional</em></td>
  <td>The page token for the next page</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #liststarredrepos-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #liststarredrepos-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/user/starred?next_page=<next_page_token>" \
  -H "Authorization: Bearer <your_access_token>"
```

### getLoggedInUser { #getloggedinuser }

Get user information for the authenticated user.

#### GET /api/v1/user/ { #getloggedinuser-get }

\*\*Authorizations: \*\*oauth2_implicit (**user:read**)

#### Responses { #getloggedinuser-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td>&lt;&lt;_userview,UserView&gt;&gt;</td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getloggedinuser-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/user/" \
  -H "Authorization: Bearer <your_access_token>"
```

### deleteStar { #deletestar }

Removes a star from a repository.

#### DELETE /api/v1/user/starred/{repository} { #deletestar-delete }

\*\*Authorizations: \*\*oauth2_implicit (**user:admin**)

#### Path parameters { #deletestar-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>repository</strong> <em>required</em></td>
  <td>The full path of the repository. e.g. namespace/name</td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #deletestar-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>204</td>
  <td>Deleted</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #deletestar-example-command }

```terminal
$ curl -X DELETE "https://quay-server.example.com/api/v1/user/starred/namespace/repository-name" \
  -H "Authorization: Bearer <your_access_token>"
```

### getUserInformation { #getuserinformation }

Get user information for the specified user.

#### GET /api/v1/users/{username} { #getuserinformation-get }

\*\*\*Authorizations: \*\*\*

#### Path parameters { #getuserinformation-path-parameters }

<table>
<thead>
<tr>
  <th>Type</th>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>path</td>
  <td><strong>username</strong> <em>required</em></td>
  <td></td>
  <td>string</td>
</tr>
</tbody>
</table>


#### Responses { #getuserinformation-responses }

<table>
<thead>
<tr>
  <th>HTTP Code</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td>200</td>
  <td>Successful invocation</td>
  <td></td>
</tr>
<tr>
  <td>400</td>
  <td>Bad Request</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>401</td>
  <td>Session required</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>403</td>
  <td>Unauthorized access</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
<tr>
  <td>404</td>
  <td>Not found</td>
  <td>&lt;&lt;_apierror,ApiError&gt;&gt;</td>
</tr>
</tbody>
</table>


#### Example command { #getuserinformation-example-command }

```terminal
$ curl -X GET "https://quay-server.example.com/api/v1/users/example_user" \
  -H "Authorization: Bearer <your_access_token>"
```

## Definitions { #definitions }

Shared schema definitions used by the API.

### ApiError { #_apierror }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>status</strong><br><br><em>optional</em>|Status code of the response.</td>
  <td>integer</td>
  <td><strong>type</strong><br><br><em>optional</em>|Reference to the type of the error.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>detail</strong><br><br><em>optional</em>|Details about the specific instance of the error.</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>title</strong><br><br><em>optional</em>|Unique error code to identify the type of error.</td>
  <td>string</td>
  <td><strong>error_message</strong><br><br><em>optional</em>|Deprecated; alias for detail</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>error_type</strong><br><br><em>optional</em>|Deprecated; alias for detail</td>
  <td>string</td>
</tr>
</tbody>
</table>


### UserView { #_userview }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>verified</strong><br><br><em>optional</em>|Whether the user's email address has been verified</td>
  <td>boolean</td>
  <td><strong>anonymous</strong><br><br><em>optional</em>|true if this user data represents a guest user</td>
</tr>
<tr>
  <td>boolean</td>
  <td><strong>email</strong><br><br><em>optional</em>|The user's email address</td>
  <td>string</td>
</tr>
<tr>
  <td><strong>avatar</strong><br><br><em>optional</em>|Avatar data representing the user's icon</td>
  <td>object</td>
  <td><strong>organizations</strong><br><br><em>optional</em>|Information about the organizations in which the user is a member</td>
</tr>
<tr>
  <td>array of object</td>
  <td><strong>logins</strong><br><br><em>optional</em>|The list of external login providers against which the user has authenticated</td>
  <td>array of object</td>
</tr>
<tr>
  <td><strong>can_create_repo</strong><br><br><em>optional</em>|Whether the user has permission to create repositories</td>
  <td>boolean</td>
  <td><strong>preferred_namespace</strong><br><br><em>optional</em>|If true, the user's namespace is the preferred namespace to display</td>
</tr>
<tr>
  <td>boolean</td>
</tr>
</tbody>
</table>


### ViewMirrorConfig { #_viewmirrorconfig }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>is_enabled</strong><br><br><em>optional</em>|Used to enable or disable synchronizations.</td>
  <td>boolean</td>
  <td><strong>external_reference</strong><br><br><em>optional</em>|Location of the external repository.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>external_registry_username</strong><br><br><em>optional</em>|Username used to authenticate with external registry.</td>
  <td></td>
</tr>
<tr>
  <td><strong>external_registry_password</strong><br><br><em>optional</em>|Password used to authenticate with external registry.</td>
  <td></td>
  <td><strong>sync_start_date</strong><br><br><em>optional</em>|Determines the next time this repository is ready for synchronization.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>sync_interval</strong><br><br><em>optional</em>|Number of seconds after next_start_date to begin synchronizing.</td>
  <td>integer</td>
</tr>
<tr>
  <td><strong>robot_username</strong><br><br><em>optional</em>|Username of robot which will be used for image pushes.</td>
  <td>string</td>
  <td><strong>root_rule</strong><br><br><em>optional</em>|A list of glob-patterns used to determine which tags should be synchronized.</td>
</tr>
<tr>
  <td>object</td>
  <td><strong>external_registry_config</strong><br><br><em>optional</em>|</td>
  <td>object</td>
</tr>
</tbody>
</table>


### ApiErrorDescription { #_apierrordescription }

<table>
<thead>
<tr>
  <th>Name</th>
  <th>Description</th>
  <th>Schema</th>
</tr>
</thead>
<tbody>
<tr>
  <td><strong>type</strong><br><br><em>optional</em>|A reference to the error type resource</td>
  <td>string</td>
  <td><strong>title</strong><br><br><em>optional</em>|The title of the error. Can be used to uniquely identify the kind of error.</td>
</tr>
<tr>
  <td>string</td>
  <td><strong>description</strong><br><br><em>optional</em>|A more detailed description of the error that may include help for fixing the issue.</td>
  <td>string</td>
</tr>
</tbody>
</table>


**Additional resources**

- [OAuth 2.0 protocol](https://oauth.net/2/)
- [Project Quay API guide](https://docs.redhat.com/en/documentation/red_hat_quay/3/html/red_hat_quay_api_guide/index)
