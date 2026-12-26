# DeepL Translate/Rewrite Workflow for Alfred

<img src='./images/screenshot.png?raw=true' width="600" />

An [Alfred workflow](https://www.alfredapp.com/workflows/) that translates and rewrites text with the [DeepL API](https://www.deepl.com/pro-api), Free or Pro.

Select text in any Mac application and press a hotkey. The workflow works out which of your two languages the text is in and translates it into the other, so one hotkey covers both directions.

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

After installing the workflow, open it in Alfred, choose **Configure Workflow**, and fill in three settings:

| Setting | What to enter |
| ------- | ------------- |
| DeepL API key | The authentication key from your DeepL account, or [where to read it from](#keeping-the-api-key-out-of-alfreds-preferences) |
| Primary language | The language you usually write in |
| Secondary language | The other language you work in |

Text in either language is translated into the other. A Japanese speaker who often works with English text, for example, sets **Primary language** to `JA` and **Secondary language** to `EN`.

Enter each language as a DeepL language code, such as `JA`, `EN`, `DE` or `ZH`. A regional variant, such as `EN-US`, `PT-BR` or `ZH-HANS`, chooses the variant the text is translated into. DeepL's list of codes is in its [language reference](https://developers.deepl.com/docs/getting-started/supported-languages).

To use the universal actions and the hotkeys, set them up in Alfred:

- **Universal actions**: in Alfred's preferences, open **Features › Universal Actions**, set a **Selection Hotkey**, and on the **Actions** tab turn on **Workflow Universal Actions** (and **Workflow File Actions** for documents).
- **Hotkeys**: the workflow has hotkey objects for translating, rewriting, capturing the screen and opening the input form, including ones that show the original text above the result. None has keys assigned; open the workflow in Alfred and double-click the ones you want to use.

To see whether a newer version is available, type `check-for-update`.

## Usage

### Translate selected text

<img src="images/flow-translate.svg" width="760" alt="Select text in any app, press the translate hotkey, and read the translation in Large Type" />

Text in your secondary language is translated into your primary language, and the other way round.

| Start from | How |
| ---------- | --- |
| Selected text | A translate hotkey, or the **DeepL Translate** universal action |
| Text you type | The keyword `deepl` followed by the text, or Alfred's fallback search (**DeepL Translate**) |
| The clipboard | The keyword `deepl-clipboard` |

With `deepl` and `deepl-clipboard`, hold `^` to show the original text above the translation. There is also a translate hotkey object that does the same.

The result appears in Alfred's Large Type and is copied to the clipboard.

```mermaid
flowchart LR
  IN["Selected text"] --> D{"Which of your<br/>two languages?"}
  D -->|"primary (JA)"| T1["translate"] --> O1["Secondary language (EN)"]
  D -->|"secondary (EN)"| T2["translate"] --> O2["Primary language (JA)"]
```

### Rewrite text

Rewrite rephrases text in the language it is already written in. Use a rewrite hotkey or the **DeepL Rewrite** universal action, or hold `⌘` with `deepl` or `deepl-clipboard` (`⌘^` to show the original text as well).

The **Rewrite engine** setting chooses how:

**DeepL Write** (`write_api`) hands the text to [DeepL Write](https://developers.deepl.com/docs/api-reference/improve-text), which rephrases it in place. It can apply a writing style or a tone (see [DeepL Write styles and tones](#deepl-write-styles-and-tones)).

```mermaid
flowchart LR
  IN["Selected text (JA)"] -- rephrase --> OUT["Improved text (JA)"]
```

**Round trip** (`round_trip`, the default) translates the text into your other language and back again. The result shows the intermediate translation above the rewritten text. It makes two translation requests, or three when the text is in your secondary language.

```mermaid
flowchart LR
  IN["Selected text (JA)"] -- translate --> MID["Intermediate text (EN)"] -- translate back --> OUT["Rewritten text (JA)"]
```

DeepL Write supports fewer languages than translation, and applies styles and tones to fewer still; see its [API reference](https://developers.deepl.com/docs/api-reference/improve-text). For a language it does not support, use round trip.

### Translate text on screen

<img src="images/flow-capture.svg" width="760" alt="Type deepl-capture in Alfred, drag over the text on screen, and read the translation in Large Type" />

Text you cannot select, such as text in an image, a video, a scanned PDF or a remote desktop, can be captured from the screen.

1. Type `deepl-capture`, or press one of the two capture hotkeys.
2. Drag over the area to translate, or press the space bar to pick a whole window. `Esc` cancels.
3. The text in the area is read with the text recognition built into macOS, lines that wrap within a paragraph are joined, and the result is translated like selected text.

Hold `^` when you choose `deepl-capture`, or use the second capture hotkey, to show the recognised text above the translation.

The first time, macOS asks you to allow Alfred to record the screen. Allow it under **System Settings › Privacy & Security › Screen & System Audio Recording**.

### Translate documents

<img src="images/flow-document.svg" width="760" alt="Send a file to DeepL Upload File, choose the direction, later type deepl-download, and the translation is saved beside the original" />

1. Send a file to **DeepL Upload File**: as a file action (select the file in Finder and press your Selection Hotkey), or by finding the file with the keyword `deepl-document`.
2. Choose the direction: from your primary language to your secondary language, or the other way round.
3. Later, type `deepl-download` and choose the file. If the translation is ready, it is saved next to the original, named after the original with the document ID added. If not, the workflow shows its status.

The formats DeepL accepts are listed in its [document translation reference](https://developers.deepl.com/docs/api-reference/document).

### Input form in the browser

<img src="images/web-ui.svg" width="760" alt="The input form: text, context, mode, source and target languages, formality, the Send button, and the last result below it" />

The keyword `deepl-textbox`, or its hotkey, opens an input form in your default browser. The form is a page inside the workflow and needs no network connection of its own.

On the form you choose the mode (**Translate**, **Rewrite · round trip** or **Rewrite · DeepL Write**), the source and target languages, and the formality, independently of the workflow's settings. In **Rewrite · DeepL Write**, an **Output variant** selector takes the place of the language and formality selectors. The form remembers your choices.

**Send text to Alfred** hands the text to the workflow. The first time, the browser asks whether to open Alfred; allow it. The result then appears below the button, while your text stays in the form to edit and send again.

### Check your usage

Type `deepl-usage` to see how many characters you have used in the current billing period, against your limit, with a breakdown by product.

## Settings

The settings are in the workflow's **Configure Workflow** panel, except one noted at the end of this section. The names in parentheses are the variables the workflow reads.

### Translation and rewriting

| Setting | What it does |
| ------- | ------------ |
| Formality (`formality`) | Whether the result leans formal or informal: `default`, `more`, `less`, `prefer_more` or `prefer_less`. Applied only to target languages that support it; DeepL Write takes no formality |
| Custom instructions (`custom_instructions`) | Instructions that steer the translation, one per line. See [below](#custom-instructions) |
| Translation model (`model_type`) | `quality_optimized`, `prefer_quality_optimized` or `latency_optimized`. Empty lets DeepL choose |
| Rewrite engine (`rewrite_engine`) | `round_trip` (default) or `write_api` |
| Writing style (`writing_style`) | DeepL Write style: `academic`, `business`, `casual` or `simple` |
| Tone (`tone`) | DeepL Write tone: `confident`, `diplomatic`, `enthusiastic` or `friendly` |
| DeepL Write target variant (`write_target_lang`) | The variant DeepL Write writes in, such as `EN-US`. Empty lets DeepL choose |
| Context (`context_input`) | Adds a step for typing context about the text before it is translated. Context guides the translation and is not billed |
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

Styles and tones need a regional variant: either leave **DeepL Write target variant** empty, so that DeepL chooses one, or set a variant that supports them, such as `EN-US` or `EN-GB`. A base code such as `EN` or `PT` supports neither, and the workflow says so if the variant you set cannot apply the style or tone you chose. With the variant left empty, DeepL may choose British spelling on one run and American on the next.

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

For 1Password, the workflow reads the key with the 1Password CLI (`op`), which is installed separately from the 1Password app: the app alone is not enough, and the CLI has to be set up on each Mac you run the workflow on. On each Mac:

1. Install the CLI: `brew install --cask 1password-cli` (or see [1Password CLI](https://developer.1password.com/docs/cli/get-started/) for other ways).
2. In the 1Password app, open **Settings › Developer** and turn on **Integrate with 1Password CLI**. Without it, the workflow reports that the CLI is not signed in.
3. Check it from Terminal without printing the key: `op read "op://Vault/Item/field" >/dev/null && echo OK`

In 1Password, choose **Copy Secret Reference** on the field that holds the key and paste the result into the workflow's setting. The CLI is looked for on Alfred's `PATH` and in `/opt/homebrew/bin` and `/usr/local/bin`. 1Password may ask you to approve the first request. If you sync Alfred's preferences between Macs, the reference travels with them, but the CLI does not.

For the keychain, add the key once in Terminal (it prompts for the key, so the key does not end up in your shell history), then enter `keychain:deepl-api-key` in the setting:

```
security add-generic-password -s deepl-api-key -a deepl -w
```

## Privacy and Data

- **Sent to DeepL**: the text you translate or rewrite, any context you add, and the documents you upload. The workflow also asks DeepL which languages support which options, and keeps the answer for a week.
- **Sent to GitHub**: `check-for-update` reads the latest version number from this repository.
- **Screen captures** are read on your Mac. Only the recognised text is sent to DeepL. The image is deleted once it has been read; if you hold `^` while selecting the area, macOS puts the image on the clipboard instead, where the translation then replaces it.
- **Results** are copied to the clipboard. With Large Type off, the latest result is also kept in `~/deepl-translate-rewrite-latest.txt`. The latest result of the input form is kept in Alfred's cache folder for the workflow until the form is opened again.
- **Documents**: the workflow keeps the file name, folder, document ID and document key of each upload in Alfred's data folder for the workflow, so that it can fetch the translation later, and drops the entry once the translation is downloaded.
- **The API key**: entered directly, it is stored in Alfred's preferences. Read through a 1Password or keychain reference, it is kept in memory only while the workflow runs and is not written anywhere.

## Troubleshooting

| Message or problem | What to do |
| ------------------ | ---------- |
| "Authentication key is required" | Enter the API key in **Configure Workflow**. A key is accepted as it appears in your DeepL account (free keys end in `:fx`), or as an `op://` or `keychain:` reference |
| "both primary_lang and secondary_lang keys must be set" | Enter both languages as DeepL language codes (see [Getting Started](#getting-started)) |
| "The 1Password CLI (op) was not found" | Install the 1Password CLI on this Mac (see [above](#keeping-the-api-key-out-of-alfreds-preferences)) |
| "The 1Password CLI is not signed in" | In the 1Password app, turn on **Settings › Developer › Integrate with 1Password CLI**. If it is already on and `op` works in Terminal, turn on Alfred under **System Settings › Privacy & Security › Full Disk Access** and restart Alfred. This lets Alfred and all its workflows read your files |
| Screen capture translates nothing | Allow Alfred under **System Settings › Privacy & Security › Screen & System Audio Recording** |
| The input form does nothing when you click the button | Allow the browser to open Alfred when it asks |

## License

The MIT License

## Disclaimer

Please make sure you understand [the difference](https://support.deepl.com/hc/en-us/articles/360021183620-DeepL-API-Free-vs-DeepL-API-Pro) between the DeepL API Free and DeepL API Pro plans.

The author of this software takes no responsibility for any damage that may result from using it.
