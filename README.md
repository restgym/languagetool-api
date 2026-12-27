# LanguageTool for RESTgym

The integration of LanguageTool in [RESTgym](https://github.com/restgym/restgym). It is a Git submodule of RESTgym (`apis/languagetool/`) and does not work on its own.

## The API

Check of the grammar and style of texts in more than 25 languages.

- **Version:** 5.2-SNAPSHOT (commit `cc9ee02`)
- **Original repository:** https://github.com/languagetool-org/languagetool
- **License:** LGPL-2.1
- **Domain:** Text processing
- **Technology:** Java 8, HTTP server of the JDK
- **Original specification:** Swagger 2.0, written by the developers
- **Operations:** 2
- **Authentication:** None
- **External services:** None. A login to languagetoolplus.com is possible only with parameters that are not in the specification

## How RESTgym runs it

The API runs on port 8081, without a database.

The API is the HTTP server of the official distribution of LanguageTool, with all its languages. The distribution is larger than 100 MB, the limit of GitHub for a file. It is stored in two parts (`languagetool-api.zip.part-*`), joined and verified when the image is built.

## Changes to the API

None. The distribution is built from the code of the original repository, without changes.

## Specifications

| Folder in `specifications/` | Content | Operations |
|---|---|---|
| `original/` | As provided by the API, unchanged | 2 |
| `standardized/` | The original adapted to RESTgym, given to the tools by default | 2 |
| `corrected/` | The standardized one, fixed to match the implementation | 2 |

### Original

Swagger 2.0 in JSON, written by the developers of LanguageTool (version 1.0.2).

Source: it was published on the website of LanguageTool, and is not in the repository. This is the [copy of May 2020 in the Internet Archive](https://web.archive.org/web/20200515090441/https://languagetool.org/http-api/languagetool-swagger.json), since the later versions describe the commercial API.

### Standardized

Changes from the original:

- **Server:** `http://localhost:8081` instead of `https://languagetool.org`.
- **Base path moved into the paths:** `/v2/check` and `/v2/languages`. In the original, the base path is `/api/v2`, but `/api` exists only on the public website.
- **Media type of the request:** `consumes: application/x-www-form-urlencoded` is added to `POST /v2/check`, since the original does not state it. Without it, the OpenAPI 3.0 version would use `multipart/form-data`, which the API does not support: it would answer 400 to every request.

### Corrected

Changes from the standardized specification:

- **Fields of the response:** the fields of `POST /v2/check` that were missing are added: `warnings`, `premiumHint` in `software`, and `type`, `ignoreForIncompleteSentence`, `contextForSureMatch` and `sourceFile` (in `rule`) in `matches`.
- **Response codes:** 400 is added to `POST /v2/check` (e.g., for an unknown language).

Some behaviors are not described:

- One of `text` and `data` is needed, and they cannot be used together.
- Some parameters depend on others: `preferredVariants` needs `language=auto`, and `enabledOnly=true` needs `enabledRules` or `enabledCategories`.

## Known behavior

These behaviors come from the original API, and RESTgym keeps them:

- The errors are plain text, without a `Content-Type`.
- `POST /v2/check` answers 500 if `data` is not valid JSON.
- The API ignores the HTTP method: e.g., `GET /v2/check` and `PUT /v2/languages` work too.
- Long texts take a long time (e.g., more than 30 seconds for 60,000 characters).
- Some operations are not in the specification (e.g., `/v2/info` and `/v2/healthcheck`).

## Changes since RESTgym 2

- **Distribution:** it is built from the original repository. That of RESTgym 2 also had Icelandic, Lithuanian and Malayalam, which the official distribution does not include, and small differences in the HTTP server.

The specification has the same operations.

The results of this API in RESTgym 3 are not comparable with those in RESTgym 2.

Other changes, common to all the APIs, are in [the list of the APIs of RESTgym](https://github.com/restgym/restgym/blob/main/apis/README.md#changes-since-restgym-2).
