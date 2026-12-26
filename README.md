# DeepL Translate/Rewrite Workflow for Alfred

<img src='./images/screenshot.png?raw=true' width="600" alt="Alfred showing the workflow's commands for the keyword deepl" />

An [Alfred workflow](https://www.alfredapp.com/workflows/) that translates and rewrites text with the [DeepL API](https://www.deepl.com/pro-api), Free or Pro.

Set two languages, and text in either one is translated into the other. Type the text in Alfred, or assign a hotkey and translate text you have selected in any app.

What it can do:

- [Translate selected text](#translate-selected-text) with a hotkey, a keyword, a universal action, or Alfred's fallback search
- [Rewrite text](#rewrite-text) in its own language, with DeepL Write or by translating it there and back
- [Translate text on screen](#translate-text-on-screen) that you cannot select, by capturing an area with the mouse
- [Translate documents](#translate-documents) such as Word, PowerPoint and PDF files
- [Use an input form in the browser](#input-form-in-the-browser) to choose the languages and mode for each request
- [Check your usage](#check-your-usage) for the current billing period

[Download the workflow](https://github.com/yohasebe/deepl-alfred-translate-rewrite-workflow/raw/main/deepl-alfred-translate-rewrite.alfredworkflow) · [Changelog](CHANGELOG.md)

## Getting Started

You need:

- [Alfred](https://www.alfredapp.com/) with the Powerpack
- A **DeepL API Free** or **DeepL API Pro** account. Create one at [deepl.com/pro-api](https://www.deepl.com/pro-api). A regular DeepL account (for the DeepL app or website) does not include API access.

Open the downloaded `.alfredworkflow` file to install it in Alfred. Then choose **Configure Workflow**, enter your API key, and check the two languages:

| Setting | What to enter |
| ------- | ------------- |
| DeepL API key | The authentication key from your DeepL account, or [where to read it from](#keeping-the-api-key-out-of-alfreds-preferences) |
| Primary language | The language you usually write in (default `JA`) |
| Secondary language | The other language you work in (default `EN`) |

Enter each language as a DeepL language code, such as `JA`, `EN`, `DE` or `ZH`. A regional variant, such as `EN-US`, `PT-BR` or `ZH-HANS`, chooses the variant the text is translated into. DeepL's list of codes is in its [language reference](https://developers.deepl.com/docs/getting-started/supported-languages).

To try it, open Alfred, type `deepl` followed by some text in one of your languages, such as `deepl Good morning`, and press Return. The translation appears in Large Type and is copied to the clipboard.

### Hotkeys and universal actions

To translate text you have selected in another app, set up one or both of these:

- **Hotkeys**: open the workflow in Alfred and double-click a hotkey object to assign keys to it. No keys are assigned by default. There are hotkeys for translating, rewriting, capturing the screen and opening the input form. **DeepL Translate** and **DeepL Rewrite** each have two with the same name: one takes the selected text and the other the clipboard, as shown in the object's **Argument** setting.
- **Universal actions**: in Alfred's preferences, open **Features › Universal Actions**, set a **Selection Hotkey**, and on the **Actions** tab turn on **Workflow Universal Actions** (and **Workflow File Actions** for documents).

To see whether a newer version is available, type `check-for-update`.

## Usage

### Translate selected text

<img src="images/flow-translate.svg" width="760" alt="Select text in any app, press the translate hotkey, and read the translation in Large Type" />

| Start from | How |
| ---------- | --- |
| Selected text | A translate hotkey, or the **DeepL Translate** universal action |
| Text you type | The keyword `deepl` followed by the text, or Alfred's fallback search (**DeepL Translate**) |
| The clipboard | The keyword `deepl-clipboard` |

To show the original text above the translation, press `^↩` (Control–Return) with `deepl` or `deepl-clipboard`, or use the hotkey marked "with original text".

By default, the result appears in Alfred's Large Type and is copied to the clipboard.

### Rewrite text

Rewrite rephrases text in the language it is already written in. Use a rewrite hotkey or the **DeepL Rewrite** universal action, or press `⌘↩` (Command–Return) with `deepl` or `deepl-clipboard`. `^⌘↩` shows the original text as well.

<img src="images/flow-rewrite.svg" width="760" alt="Round trip translation translates the text into the other language and back; DeepL Write rephrases it in the same language" />

Choose the method with the **Rewrite engine** setting:

- **Round trip translation** (the default) translates the text into your other language and back. The intermediate translation is shown above the rewritten text. It makes two translation requests, or three when the text is in your secondary language.
- **DeepL Write** rephrases the text without translating it, and can apply a [writing style or tone](#deepl-write-styles-and-tones). It supports fewer languages than translation; see its [API reference](https://developers.deepl.com/docs/api-reference/improve-text).

### Translate text on screen

<img src="images/flow-capture.svg" width="760" alt="Type deepl-capture in Alfred, drag over the text on screen, and read the translation in Large Type" />

Text you cannot select, such as text in an image, a video, a scanned PDF or a remote desktop, can be captured from the screen.

1. Type `deepl-capture` and press Return, or use a capture hotkey.
2. Drag over the area to translate, or press the space bar to pick a whole window. `Esc` cancels.
3. The text in the area is read with the text recognition built into macOS, lines that wrap within a paragraph are joined, and the result is translated like selected text.

To show the recognised text above the translation, press `^↩` with `deepl-capture`, or use the capture hotkey marked "with original text". Release `^` before you drag.

The first time, macOS asks you to allow Alfred to record the screen. Allow it under **System Settings › Privacy & Security › Screen & System Audio Recording**.

### Translate documents

<img src="images/flow-document.svg" width="760" alt="Send a file to DeepL Upload File, choose the direction, confirm the optional context, then select the file in deepl-download to save the translation beside the original" />

1. Select a file in Finder, press your Selection Hotkey and choose **DeepL Upload File**. Or type `deepl-document` followed by the file name, and choose the file.
2. Choose the direction: from your primary language to your secondary language, or the other way round.
3. At **Input context description**, type any context for the translation, or leave it empty, and press Return. The file is then uploaded.
4. Later, type `deepl-download` and choose the file. If the translation is ready, it is saved next to the original, with the document ID added to the file name, and its path is copied to the clipboard. If not, the workflow shows its status.

The formats DeepL accepts are listed in its [document translation reference](https://developers.deepl.com/docs/api-reference/document).

### Input form in the browser

<img src="images/web-ui.svg" width="760" alt="The input form: text, context, mode, source and target languages, formality, the Send button, and the last result below it" />

Type `deepl-textbox`, or use its hotkey, to open an input form in your default browser. The form is a page the workflow creates on your Mac.

Enter your text, choose a mode, and set the options for it:

- **Translate**: source language, target language and formality
- **Rewrite · round trip**: original language, intermediate language and formality
- **Rewrite · DeepL Write**: output variant. The style or tone is set in **Configure Workflow**

Click **Send text to Alfred**. The first time, the browser asks whether to open Alfred; allow it. The result appears below the button, and your text stays in the form so that you can edit and send it again.

### Check your usage

Type `deepl-usage` to see how many characters you have used in the current billing period, against your limit. If DeepL reports usage by product, that is shown too.

## Settings

The settings are in the workflow's **Configure Workflow** panel, except one noted at the end of this section. The names in parentheses are the variables the workflow reads.

### Translation and rewriting

| Setting | What it does |
| ------- | ------------ |
| Formality (`formality`) | How formal the result is: **Default**, **More formal**, **Less formal**, **Prefer more formal** or **Prefer less formal**. Applied only to target languages that support it, and not used by DeepL Write |
| Custom instructions (`custom_instructions`) | Instructions that steer the translation, one per line. See [below](#custom-instructions) |
| Translation model (`model_type`) | **Automatic** (default; DeepL chooses), **Quality optimized**, **Prefer quality optimized** or **Latency optimized** |
| Rewrite engine (`rewrite_engine`) | **Round trip translation** (default) or **DeepL Write**. See [Rewrite text](#rewrite-text) |
| Writing style (`writing_style`) | For DeepL Write: **None** (default), **Academic**, **Business**, **Casual** or **Simple** |
| Tone (`tone`) | For DeepL Write: **None** (default), **Confident**, **Diplomatic**, **Enthusiastic** or **Friendly** |
| DeepL Write target variant (`write_target_lang`) | The variant DeepL Write writes in, such as `EN-US`. Empty lets DeepL choose |
| Context (`context_input`) | Asks for context before translating text; press Return to skip it. Context guides the translation and is not billed. Documents always ask, and DeepL Write does not use it |
| Formatting (`preserve_formatting`) | Stops DeepL from correcting punctuation and capitalisation at the start and end of the text |

#### Custom instructions

Write one instruction per line, in plain language, for example:

```
Keep technical terms in English.
Use plain, non-polite form.
```

DeepL accepts up to 10 instructions of up to 300 characters each. For target languages that do not accept custom instructions, the workflow leaves them out.

#### DeepL Write styles and tones

Set a writing style or a tone, not both.

Both work with **DeepL Write target variant** left empty, in which case DeepL chooses the variant. To choose between American and British English, or Brazilian and European Portuguese, enter `EN-US`, `EN-GB`, `PT-BR` or `PT-PT`. Plain `EN` and `PT` support neither styles nor tones. The languages that support styles and tones are listed under **Output variant** in the [input form](#input-form-in-the-browser).

### Output

| Setting | What it does |
| ------- | ------------ |
| Large Type (`use_largetype`) | Shows the result in Large Type (on by default). When off, the result is written to `~/deepl-translate-rewrite-latest.txt` and opened in your default text editor |
| Japanese line width (`ja_text_width`) | Wraps Japanese results in Large Type at this many characters |
| Sound (`sound`) | Plays a sound when the result is ready (on by default) |
| Speech (`speak`) | Reads the result aloud with the voice set in **System Settings › Accessibility › Spoken Content** |
| Maximum characters (`max_characters`) | Refuses text longer than this (default 20000). Does not apply to documents |
| Documents (`open_file`) | Opens a translated document once it is downloaded |
| Watermark (`enable_watermark`) | Asks DeepL to stamp "Translated by DeepL" on translated `.docx` and `.pdf` files |

One more variable, `split_sentences`, is in the workflow's environment variables (the `[x]` button in Alfred's workflow editor) rather than in **Configure Workflow**. It sets how DeepL splits text into sentences: `nonewlines` (the default; at punctuation only), `1` (at punctuation and newlines) or `0` (not at all).

### Keeping the API key out of Alfred's preferences

Alfred saves what you enter in **Configure Workflow** as plain text in the workflow's `prefs.plist`, and if you sync Alfred's preferences, the key is synced with them. Instead of the key itself, the **DeepL API key** field accepts a reference to where the key is stored:

| Enter | The key is read from |
| ----- | -------------------- |
| The key itself | The field |
| `op://Vault/Item/field` | 1Password, with the 1Password CLI (`op read`) |
| `keychain:<item name>` | The macOS keychain (`security find-generic-password -s <item name> -w`) |

For 1Password, you also need the 1Password CLI (`op`), which is separate from the 1Password app. Set it up on each Mac that runs the workflow:

1. Install the CLI: `brew install --cask 1password-cli` (or see [1Password CLI](https://developer.1password.com/docs/cli/get-started/) for other ways).
2. In the 1Password app, open **Settings › Developer** and turn on **Integrate with 1Password CLI**.
3. In 1Password, choose **Copy Secret Reference** on the field that holds the key, and paste the reference into **DeepL API key**.
4. In Terminal, run this with your own reference. It prints `OK` if the key can be read, without showing the key:

```
op read "op://Vault/Item/field" >/dev/null && echo OK
```

1Password may ask you to approve the first request.

For the keychain, add the key once in Terminal (it prompts for the key, so the key does not end up in your shell history), then enter `keychain:deepl-api-key` in the setting:

```
security add-generic-password -s deepl-api-key -a deepl -w
```

## Privacy and Data

- **Sent to DeepL**: the text you translate or rewrite, your context and custom instructions, and the documents you upload with their file names. The workflow also asks DeepL which languages support which options, and keeps the answer for a week.
- **Sent to GitHub**: `check-for-update` reads the latest version number from this repository.
- **Screen captures** are read on your Mac. Only the recognised text is sent to DeepL. The image is deleted once it has been read; if you hold `^` while selecting the area, macOS puts the image on the clipboard instead. The translation then replaces it, but if reading or translating the text fails, the image stays there.
- **Results** are copied to the clipboard. For a downloaded document, the path of the file is copied. With Large Type off, the latest result is also kept in `~/deepl-translate-rewrite-latest.txt`. The latest result of the input form is kept in Alfred's cache folder for the workflow until the form is opened again.
- **Documents**: the workflow keeps the file name, folder, document ID and document key of each upload in Alfred's data folder for the workflow, so that it can fetch the translation later, and drops the entry once the translation is downloaded.
- **The API key**: entered directly, it is stored in Alfred's preferences. Read through a 1Password or keychain reference, it is kept in memory only while the workflow runs and is not written anywhere.

## Troubleshooting

| Message or problem | What to do |
| ------------------ | ---------- |
| "Authentication key is required" | Enter the API key in **Configure Workflow**. A key is accepted as it appears in your DeepL account (free keys end in `:fx`), or as an `op://` or `keychain:` reference |
| "both primary_lang and secondary_lang keys must be set" | Enter both languages as DeepL language codes (see [Getting Started](#getting-started)) |
| "The 1Password CLI (op) was not found" | Install the 1Password CLI on this Mac (see [above](#keeping-the-api-key-out-of-alfreds-preferences)). The workflow looks for it on Alfred's `PATH`, in `/opt/homebrew/bin` and in `/usr/local/bin` |
| "The 1Password CLI is not signed in" | Turn on **Integrate with 1Password CLI**, and test your reference in Terminal (see [above](#keeping-the-api-key-out-of-alfreds-preferences)). If it works there but not in the workflow, macOS may be blocking Alfred. Either use a `keychain:` reference instead, or turn on Alfred under **System Settings › Privacy & Security › Full Disk Access** and restart it; that lets every Alfred workflow read your files |
| Screen capture translates nothing | Allow Alfred under **System Settings › Privacy & Security › Screen & System Audio Recording** |
| The input form does nothing when you click the button | Allow the browser to open Alfred when it asks |

## License

The MIT License

## Disclaimer

Please make sure you understand [the difference](https://support.deepl.com/hc/en-us/articles/360021183620-DeepL-API-Free-vs-DeepL-API-Pro) between the DeepL API Free and DeepL API Pro plans.

The author of this software takes no responsibility for any damage that may result from using it.
