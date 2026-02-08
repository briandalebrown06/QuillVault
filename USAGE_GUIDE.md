# QuillVault Usage Guide

## Getting Started in 5 Minutes

### 1. First Launch
When you open QuillVault for the first time:
- The app creates default projects (Blueberry, Musicals, Music, etc.)
- Your vault is empty and ready for content
- Everything is stored locally on your device

### 2. Import Your First Files

**Option A: Drag & Drop**
1. Tap the **Import** button on the Vault tab
2. Drop files into the drop zone
3. Files are automatically categorized
4. You'll see them appear in your vault immediately

**Option B: File Picker**
1. Tap the **Import** button
2. Click the drop zone to open file picker
3. Select multiple files at once
4. Tap Open

**What Gets Auto-Detected:**
- Lyrics → Detects `[Verse]`, `[Chorus]` tags
- Screenplays → Detects `INT.`, `EXT.` formatting
- Musicals → Detects `ACT`, `Scene`, song markers
- Prose → Long-form text without script formatting
- Research → Shorter docs or imported PDFs

### 3. Your First Edit

1. **Tap any document** in the vault to open it
2. The editor loads with:
   - Document title at top
   - Content in the textarea
   - Metadata (project, folder, status, tags)
   - Word count at bottom

3. **Make changes**:
   - Type normally
   - Auto-saves every 3 seconds
   - Word count updates live

4. **Save a version**:
   - Tap "Save Version" button
   - Add a note like "rewrote chorus" (optional)
   - Version number increments (v1 → v2)

### 4. Create a New Document

1. Tap **New** button on Vault tab
2. Choose document type from dropdown
3. Fill in:
   - Title
   - Project (select from dropdown)
   - Folder path (optional, e.g., "Lyrics/2024")
   - Status (draft/canon/scrap/reference)
   - Tags (comma-separated)
4. Start writing
5. Tap "Save Version" when done

## Core Workflows

### For Musical Theatre Writers

**Organizing a show:**
```
Project: Musicals
Folder: ShowName/
  ├─ Scripts/
  │  ├─ Act1.md
  │  └─ Act2.md
  ├─ Song Lists/
  │  └─ SongOrder.md
  └─ Lyrics/
     ├─ OpeningNumber.md
     ├─ ACT1Song.md
     └─ Finale.md
```

**Writing a song:**
1. Create new doc, type = "lyrics"
2. Use template:
```
[Verse 1]
Lyrics here...

[Chorus]
Lyrics here...

[Verse 2]
Lyrics here...

[Bridge]
Lyrics here...

[Chorus]
```
3. Save version after each draft
4. Export as .md for Suno or other tools

### For Novel Writers

**Organizing a book:**
```
Project: Blueberry
Folder: Stories/NovelName/
  ├─ Chapter01.md
  ├─ Chapter02.md
  ├─ Chapter03.md
  └─ Notes.md
```

**Version workflow:**
1. Write chapter
2. Save version: "first draft"
3. Edit chapter
4. Save version: "second draft - added scene"
5. Polish chapter
6. Save version: "final draft"
7. View history to restore any version

**Export workflow:**
1. Go to Tools tab
2. Tap "Bulk Export"
3. Filter by project: "Blueberry"
4. Choose format: Markdown
5. Download combined file with all chapters

### For Lyric Writers

**Fast workflow:**
1. Import existing lyrics (or create new)
2. Edit in lyrics mode (auto-formatted)
3. Save versions after each revision
4. Export to Markdown
5. Copy/paste into Suno or other AI tools

**Organizing:**
```
Project: Music
Folder: Album2024/
  ├─ Song1.md
  ├─ Song2.md
  └─ Concepts.md
```

### For Screenplay Writers

**Script format:**
```
INT. COFFEE SHOP - DAY

SARAH sits alone, staring at her phone.

MICHAEL enters, spots her, approaches.

MICHAEL
Hey. Been a while.

SARAH
(not looking up)
Not long enough.
```

QuillVault preserves this formatting. Use the screenplay template for auto-suggestions.

## Search

### Quick Search
1. Tap search icon (top right)
2. Type your query
3. Results appear instantly
4. Tap any result to open that doc

### What It Searches
- Document titles
- Full content
- Tags
- You can search within filtered results

### Search Tips
- Short queries work best: "violet wonka"
- Exact phrases: use plain text, no quotes needed
- Use filters first, then search within filtered results

## Version History

### View History
1. Open a document in editor
2. Tap "History" button (bottom left)
3. See all versions with dates and notes
4. Tap "Restore" to load that version

### How Versions Work
- **Auto-save**: Updates current version without incrementing
- **Save Version**: Creates new numbered version
- **Version notes**: Optional but recommended for clarity
- **Restore**: Loads old content, then saves as new version

Example:
```
v1 - Initial draft (auto-created on first save)
v2 - Added opening scene (you saved with note)
v3 - Rewrote dialogue (you saved with note)
v4 - Final polish (you saved with note)
```

You can restore v2, which loads that content, then save as v5.

## Filtering & Organization

### Filter Bar
Use dropdowns to filter by:
- **Project**: Show only docs from one project
- **Type**: Show only lyrics, prose, etc.
- **Status**: Show only canon, draft, etc.

Filters stack. Example:
- Project: Musicals
- Type: Lyrics
- Status: Canon
= Shows only finalized musical lyrics

### Projects
Default projects:
- Blueberry (your novel/creative work)
- Musicals
- Music (songs, lyrics, audio)
- Scripts (screenplays, short films)
- Research (sources, notes, PDFs)
- Personal (anything else)

**Add projects:**
1. Settings → Projects
2. Tap "Add Project"
3. Enter name
4. New project appears in dropdowns

**Delete projects:**
1. Settings → Projects
2. Tap "Delete" next to project
3. Documents are NOT deleted, just lose project tag

### Folders
Folders are just text paths:
- `Lyrics/2024`
- `Stories/BookName/Drafts`
- `Research/Sources/Academic`

They're for organization only. No actual folder structure.

## Tools

### File Converter

**Use case:** Convert ChatGPT exports to Markdown

1. Tools tab → File Converter
2. Select .json or .html files
3. Choose output: Markdown
4. Tap "Convert"
5. Files download automatically

**Why:** Markdown is better for AI training and readability than JSON/HTML.

### File Splitter

**Use case:** Your 50MB ChatGPT export is too big to upload anywhere

1. Tools tab → File Splitter
2. Select large file
3. Choose chunk size (512KB default)
4. Tap "Split File"
5. Download multiple smaller files

**Result:** `bigfile_part1.json`, `bigfile_part2.json`, etc.

### Bulk Export

**Use case:** Export an entire project at once

1. Tools tab → Bulk Export
2. Choose format (Markdown recommended)
3. Filter by project (or export all)
4. Tap "Export"
5. Download single combined file

**Format:** Each doc separated by `---`, with metadata at top.

### Backup/Restore

**Backup:**
1. Tools tab → Backup & Restore
2. Tap "Create Backup"
3. Save .json file to iCloud/Drive
4. Do this weekly

**Restore:**
1. Tools tab → Backup & Restore
2. Select backup .json file
3. Confirm (this replaces all data)
4. Vault reloads with restored content

## Storage Management

### Check Storage
Settings → Storage Used

Shows: `15.3 MB / 500 MB (3.1%)`

### What Uses Space
- Document content (text is small)
- Version history (1 version = 1 copy of content)
- Imported files (large files add up)

### Reduce Storage
1. Delete old documents you don't need
2. Limit version history (manually delete old versions in future updates)
3. Export and clear old projects
4. Use external storage (Drive) for archives

### Limits
- Typical mobile: 50-500MB depending on device
- Desktop: Often higher
- If you hit the limit, export and clear old content

## Export Strategies

### For AI Training
**Best format:** Markdown
1. Export project as Markdown
2. If over 10MB, use File Splitter
3. Upload chunks to AI tools

### For Sharing
**Best format:** PDF (coming soon) or Markdown
- Markdown is readable in any text editor
- Share via iCloud, Drive, email, etc.

### For Backup
**Best format:** JSON (full vault backup)
- Contains all metadata, versions, settings
- Restore exactly as it was

## Tips & Tricks

### Speed Tricks
- Use keyboard shortcut: `Cmd/Ctrl + S` to save version
- Double-tap a doc to open quickly
- Search shortcuts: type fast, results update live

### Organization Tricks
- Use tags for cross-project themes: `horror`, `comedy`, `urgent`
- Status workflow: `draft` → `canon` → `reference`
- Keep `scrap` status for ideas you might revisit

### Writing Tricks
- Save versions often with notes (e.g., "before major edit")
- Use version history as your undo buffer
- Export regularly for external backup

### Import Tricks
- Import all related files at once (auto-categorizes)
- Fix categorization in editor if wrong
- Use ChatGPT export for conversation archives

## Troubleshooting

### App won't load
1. Clear browser cache
2. Reinstall PWA (remove from home screen, re-add)
3. Check browser console for errors

### Documents disappeared
1. Check filters (might be filtering them out)
2. Try search (might be miscategorized)
3. Restore from backup if you have one

### Import failed
1. Check file format (only supported types work)
2. Large files (>50MB) might time out
3. Try splitting file first, then import chunks

### Can't save version
1. Check title is filled in
2. Try auto-save first (wait 3 seconds)
3. Check storage isn't full

### Storage full
1. Settings → Storage Used
2. Export old projects
3. Delete unused documents
4. Consider backup → clear → selective restore

## Advanced Usage

### Cross-Device Strategy
QuillVault is single-device by design, but you can:
1. Backup on Device A
2. Upload backup to iCloud/Drive
3. Download backup on Device B
4. Restore on Device B

Repeat as needed. Manual sync.

### Multi-Project Workflows
Example: Writing a musical AND a novel:
- Keep separate projects: "Musical2024", "NovelDraft"
- Use tags for cross-themes: `protagonist`, `antagonist`
- Filter + search to find related content
- Export each project separately when done

### Collaboration Workaround
QuillVault is single-user, but:
1. Export your work as Markdown
2. Share via Drive/Dropbox
3. Collaborator edits in their tool
4. Import updated version back
5. Compare versions manually

### Research Workflow
1. Import PDFs (basic text extraction)
2. Create research notes per source
3. Tag with topics: `psychology`, `neuroscience`
4. Search across all notes
5. Export combined research doc for reference

## Keyboard Shortcuts

**Editor:**
- `Cmd/Ctrl + S` - Save version

**More coming in future updates**

## Getting Help

QuillVault is self-contained and private. For issues:
1. Check this guide
2. Check browser console (F12) for errors
3. Try backup → reinstall → restore
4. File an issue if using GitHub version

---

**Remember:** Everything is local. Nothing syncs automatically. Backup regularly.
