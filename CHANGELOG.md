# Changelog

## 2.2.3

- Fixed: Japanese results could fail to appear in Large Type, or show other text copied in the meantime
- Fixed: a document upload was reported as successful even when DeepL returned no usable document key
- `check-for-update` accepts `github_repo` only in the form `https://github.com/OWNER/REPO` or `github.com/OWNER/REPO`

## 2.2.2

- Fixed: the handling of input text. Update to this version

## 2.2.1

- Primary and secondary languages accept any DeepL language code, including three-letter codes and regional variants such as `ZH-HANS` or `ES-419`
- Fixed: translating text or documents failed when a language was set with a regional variant, such as `EN-US`
- The workflow is distributed with no hotkeys assigned
- Document translation no longer keeps a log of uploads and downloads. To remove the log an earlier version kept, delete `deepl-doc-log.json` from the workflow's folder in `~/Library/Application Support/Alfred/Workflow Data/`

## 2.2.0

- The API key setting accepts a 1Password reference (`op://…`) or a keychain item (`keychain:<name>`) instead of the key itself
- Document bookkeeping no longer falls back to the workflow folder when a script is run outside Alfred

## 2.1.0

- `deepl-capture` and its hotkeys translate text on screen: drag over an area, and the text in it is read with the text recognition built into macOS and translated

## 2.0.0

- The browser input form ships inside the workflow instead of on GitHub Pages
- The input form shows the result of each request below the button, offers both rewrite engines, and sizes its fields to their content
- The `rewrite_engine`, `writing_style`, `tone` and `write_target_lang` settings rewrite text with DeepL Write
- The `custom_instructions` and `model_type` settings steer translation
- All settings are in Alfred's Configure Workflow panel
- Formality support is read from the DeepL API instead of a built-in list
- Translation covers 125 target languages
- `deepl-usage` reports usage per product
- Document translation accepts more formats, and the `enable_watermark` setting stamps a watermark
- Document bookkeeping is kept outside the workflow folder
- Requests to DeepL time out instead of waiting indefinitely
- Fixed: the input form's Context field was not sent
- Fixed: multi-line text from the input form kept the formality marker as part of the text
- Fixed: the download list was sorted oldest first

## 1.8.0

- Fixed: authentication with the current DeepL API failed
- Fixed: Large Type did not appear on Alfred 5.7 and later
- Error messages say more about what went wrong
- `context_input` is off by default

## 1.7.0

- The `context` parameter sends context with the text to guide the translation

## 1.6.3

- The input form sets `formality`

## 1.6.2

- `formality` applies in both translate and rewrite

## 1.6.0

- The `formality` setting chooses formal or informal language (default: `default`)

## 1.5.2

- The `speak` setting reads the result aloud (default: off)

## 1.5.1

- No changes visible to users

## 1.5.0

- `deepl-textbox` opens an input form in the browser

## 1.4.0

- `check-for-update` checks for a newer version

## 1.3.3

- The `open_file` setting opens a translated document once it is downloaded

## 1.3.2

- Selected text is read with Alfred's own feature

## 1.3.1

- Universal actions translate and rewrite selected text
