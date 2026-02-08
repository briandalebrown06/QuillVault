# QuillVault

**Your offline-first writing OS for iPhone, iPad, and web.**

QuillVault is a Progressive Web App (PWA) that acts as a personal archive, writing studio, and memory system for creative writers. Everything runs locally in your browser with full offline support.

## Features

### Core Vault
- **Organize everything**: Projects, folders, documents with automatic categorization
- **Import any format**: TXT, MD, JSON, HTML, PDF, CSV, JSONL, DOCX (text extraction)
- **Full-text search**: Find anything instantly across your entire archive
- **Smart filtering**: By project, type, status, and tags
- **Version history**: Every save creates a version with optional notes

### Editor
- **Template modes**: Prose, lyrics, screenplay, musical, research notes
- **Auto-formatting**: Type-specific helpers and shortcuts
- **Auto-save**: Never lose your work
- **Word count**: Live tracking as you type
- **Versioning**: Save checkpoints with notes, restore any version

### Tools
- **File Converter**: JSON/HTML → Markdown for AI training
- **File Splitter**: Break huge files into manageable chunks
- **Bulk Export**: Export entire projects at once
- **Backup/Restore**: Full vault backups in JSON format

## Installation

### iPhone/iPad (Recommended)
1. Open Safari and navigate to where you're hosting QuillVault
2. Tap the Share button
3. Select "Add to Home Screen"
4. Name it "QuillVault" and tap Add
5. Launch from your home screen like a native app

### Desktop
1. Open Chrome, Edge, or Safari
2. Navigate to your QuillVault URL
3. Look for the install prompt or click the install icon in the address bar
4. Click "Install"

## Quick Start

1. **Import your files**: Tap Import on the Vault tab, select files
2. **Auto-categorization**: Files are automatically sorted by content
3. **Edit anything**: Tap a document to open it in the editor
4. **Save versions**: Tap "Save Version" to create a checkpoint
5. **Search**: Tap the search icon to find anything

## Supported File Types

### Import
- **Text**: .txt, .md, .csv
- **Documents**: .html, .htm, .docx (text extraction), .pdf (basic)
- **Data**: .json, .jsonl (including ChatGPT exports)
- **Scripts**: .fountain, .srt, .vtt

### Export
- **Formats**: Markdown, JSON, TXT
- **Single or bulk**: Export one doc or entire projects

## Projects & Organization

QuillVault comes with default projects:
- Blueberry
- Musicals  
- Music
- Scripts
- Research
- Personal

Add more in Settings. Documents auto-categorize based on content:
- Lyrics detected from `[Verse]`, `[Chorus]` tags
- Screenplays from `INT.`, `EXT.`
- Musicals from `ACT`, `Scene`, song markers
- Prose from length and structure

## Special Features

### ChatGPT Export Handling
QuillVault automatically parses ChatGPT conversation exports:
- Extracts each conversation as a separate document
- Preserves message structure
- Converts to readable Markdown

### Version History
Every time you save:
- New version created
- Optional note (e.g., "tightened chorus")
- Full content saved
- Restore any version later

### Big File Tools
- **Splitter**: Break 50MB+ files into 500KB chunks
- **Converter**: JSON → Markdown for feeding other AIs
- **Training Packs**: Export formatted for AI ingestion

## Storage

QuillVault uses IndexedDB (browser local storage):
- **Typical limit**: 50MB-500MB depending on device
- **Unlimited quota requests**: Available on most browsers
- **All offline**: Nothing leaves your device unless you export

Check storage usage in Settings.

## Data Safety

- **Local-first**: Everything stored on your device
- **No cloud**: No automatic syncing or uploads
- **You control exports**: Manual backup/restore only
- **Version history**: Undo any change by restoring a version

## Workflow Examples

### For Novel Writing
1. Import existing chapters (DOCX or TXT)
2. Edit in prose mode
3. Save versions at major milestones
4. Export entire project as single Markdown file

### For Lyrics & Music
1. Create docs with lyrics template
2. Use `[Verse]`, `[Chorus]`, `[Bridge]` structure
3. Save versions after each revision
4. Export to Markdown for Suno or other tools

### For Research
1. Import PDFs, HTML, JSON sources
2. Create research notes with extracted quotes
3. Tag everything
4. Search across all sources instantly

### For Screenplays
1. Use screenplay template
2. Auto-format with INT./EXT.
3. Save scene versions
4. Export as Fountain or plain text

## Advanced Usage

### Backup Strategy
1. Settings → Backup & Restore → Create Backup
2. Save JSON file to iCloud/Google Drive
3. Schedule regular backups (weekly recommended)

### Feeding Other AIs
1. Tools → File Converter
2. Convert JSON/HTML to Markdown
3. Split large files if needed
4. Upload chunks to your preferred AI

### Mass Import
1. Drag and drop multiple files
2. Auto-categorization runs on each
3. Manual override available in editor
4. Bulk operations in Tools tab

## Technical Notes

### What It Is
- Progressive Web App (PWA)
- Pure JavaScript, no framework
- IndexedDB for storage
- Works 100% offline after first load

### What It's Not
- Not a native iOS app (no App Store)
- Not a cloud service (no syncing)
- Not a collaborative tool (single-user only)

### Browser Compatibility
- **Best**: Safari (iOS/Mac), Chrome (Android/Desktop)
- **Good**: Edge, Brave
- **Limited**: Firefox (PWA support varies)

## Privacy

QuillVault is completely private:
- No analytics
- No tracking
- No telemetry
- No external requests
- All data stays on your device

## Roadmap

### Phase 1 (Current)
✅ Vault + import/export  
✅ Editor with versioning  
✅ File conversion tools  
✅ Search and filtering  

### Phase 2 (Next)
- [ ] AI writing partner (bring your own API key)
- [ ] RAG context injection from vault
- [ ] Advanced screenplay formatting
- [ ] PDF text extraction (full)

### Phase 3 (Future)
- [ ] Audio file storage + playback
- [ ] Video timestamp notes
- [ ] Cross-device sync (optional)
- [ ] Collaboration features

## Support

QuillVault is a self-contained tool. For issues:
1. Check browser console for errors
2. Try Settings → Backup → Create Backup
3. Clear browser cache and reinstall
4. Restore from backup after reinstall

## License

This is open-source software. Use it however you want.

---

**Built for writers who want control over their work.**  
No subscriptions. No cloud. No limits.
