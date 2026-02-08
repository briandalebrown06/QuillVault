// Editor functionality

class Editor {
    constructor() {
        this.currentDoc = null;
        this.isDirty = false;
        this.autoSaveTimer = null;
        this.initElements();
        this.initEventListeners();
    }

    initElements() {
        this.titleInput = document.getElementById('doc-title');
        this.textarea = document.getElementById('editor');
        this.typeSelect = document.getElementById('doc-type');
        this.projectSelect = document.getElementById('doc-project');
        this.folderInput = document.getElementById('doc-folder');
        this.statusSelect = document.getElementById('doc-status');
        this.tagsInput = document.getElementById('doc-tags');
        this.wordCount = document.getElementById('word-count');
        this.versionDisplay = document.getElementById('version-display');
        this.saveVersionBtn = document.getElementById('save-version-btn');
        this.versionHistoryBtn = document.getElementById('version-history-btn');
    }

    initEventListeners() {
        // Content changes
        this.textarea.addEventListener('input', () => {
            this.isDirty = true;
            this.updateWordCount();
            this.scheduleAutoSave();
        });

        this.titleInput.addEventListener('input', () => {
            this.isDirty = true;
            this.scheduleAutoSave();
        });

        // Metadata changes
        [this.typeSelect, this.projectSelect, this.folderInput, this.statusSelect, this.tagsInput].forEach(el => {
            el.addEventListener('change', () => {
                this.isDirty = true;
                this.scheduleAutoSave();
            });
        });

        // Save version button
        this.saveVersionBtn.addEventListener('click', () => this.saveVersion());

        // Version history button
        this.versionHistoryBtn.addEventListener('click', () => this.showVersionHistory());

        // Type-specific formatting
        this.typeSelect.addEventListener('change', () => this.applyTypeFormatting());

        // Keyboard shortcuts
        this.textarea.addEventListener('keydown', (e) => {
            if (e.metaKey || e.ctrlKey) {
                if (e.key === 's') {
                    e.preventDefault();
                    this.saveVersion();
                }
            }
        });
    }

    // Load document into editor
    async loadDocument(docId) {
        const doc = await db.getDocument(docId);
        if (!doc) {
            utils.showToast('Document not found', 'error');
            return;
        }

        this.currentDoc = doc;
        this.titleInput.value = doc.title || '';
        this.textarea.value = doc.content || '';
        this.typeSelect.value = doc.type || 'note';
        this.projectSelect.value = doc.project || '';
        this.folderInput.value = doc.folder || '';
        this.statusSelect.value = doc.status || 'draft';
        this.tagsInput.value = doc.tags ? doc.tags.join(', ') : '';
        this.versionDisplay.textContent = `v${doc.version || 1}`;
        
        this.updateWordCount();
        this.isDirty = false;
        this.applyTypeFormatting();

        // Switch to write tab
        document.querySelector('[data-tab="write"]').click();
    }

    // Create new document
    newDocument(type = 'note') {
        this.currentDoc = null;
        this.titleInput.value = '';
        this.textarea.value = '';
        this.typeSelect.value = type;
        this.projectSelect.value = '';
        this.folderInput.value = '';
        this.statusSelect.value = 'draft';
        this.tagsInput.value = '';
        this.versionDisplay.textContent = 'v1';
        
        this.updateWordCount();
        this.isDirty = false;
        this.applyTypeFormatting();

        // Switch to write tab
        document.querySelector('[data-tab="write"]').click();
    }

    // Update word count
    updateWordCount() {
        const count = utils.countWords(this.textarea.value);
        this.wordCount.textContent = `${count.toLocaleString()} words`;
    }

    // Schedule auto-save
    scheduleAutoSave() {
        if (this.autoSaveTimer) {
            clearTimeout(this.autoSaveTimer);
        }
        this.autoSaveTimer = setTimeout(() => this.autoSave(), 3000);
    }

    // Auto-save without creating new version
    async autoSave() {
        if (!this.isDirty) return;

        const docData = this.gatherDocumentData();
        
        try {
            if (this.currentDoc) {
                await db.updateDocument(this.currentDoc.id, docData);
                this.currentDoc = await db.getDocument(this.currentDoc.id);
            } else {
                const docId = await db.addDocument(docData);
                this.currentDoc = await db.getDocument(docId);
                this.versionDisplay.textContent = `v${this.currentDoc.version}`;
            }
            this.isDirty = false;
        } catch (error) {
            console.error('Auto-save error:', error);
        }
    }

    // Save new version
    async saveVersion() {
        const docData = this.gatherDocumentData();
        
        if (!docData.title.trim()) {
            utils.showToast('Please enter a title', 'error');
            return;
        }

        const note = prompt('Version note (optional):');
        
        try {
            if (this.currentDoc) {
                // Update existing document
                const newVersion = (this.currentDoc.version || 1) + 1;
                await db.updateDocument(this.currentDoc.id, {
                    ...docData,
                    version: newVersion
                });
                await db.addVersion(this.currentDoc.id, docData.content, newVersion, note || '');
                this.currentDoc = await db.getDocument(this.currentDoc.id);
                this.versionDisplay.textContent = `v${newVersion}`;
                utils.showToast(`Saved as v${newVersion}`, 'success');
            } else {
                // Create new document
                const docId = await db.addDocument(docData);
                this.currentDoc = await db.getDocument(docId);
                this.versionDisplay.textContent = `v1`;
                utils.showToast('Document created', 'success');
            }
            
            this.isDirty = false;
            
            // Refresh vault
            if (window.vault) {
                await window.vault.loadDocuments();
            }
        } catch (error) {
            console.error('Save error:', error);
            utils.showToast('Failed to save', 'error');
        }
    }

    // Gather document data from form
    gatherDocumentData() {
        return {
            title: this.titleInput.value.trim() || 'Untitled',
            content: this.textarea.value,
            type: this.typeSelect.value,
            project: this.projectSelect.value,
            folder: this.folderInput.value,
            status: this.statusSelect.value,
            tags: utils.parseTags(this.tagsInput.value)
        };
    }

    // Show version history
    async showVersionHistory() {
        if (!this.currentDoc) {
            utils.showToast('No document loaded', 'error');
            return;
        }

        const modal = document.getElementById('version-modal');
        const versionList = document.getElementById('version-list');
        
        const versions = await db.getVersionsByDocId(this.currentDoc.id);
        
        if (versions.length === 0) {
            versionList.innerHTML = '<p class="empty-state">No version history available</p>';
        } else {
            versionList.innerHTML = versions.map(v => `
                <div class="version-item" data-version-id="${v.id}">
                    <div class="version-header">
                        <span class="version-number">v${v.versionNumber}</span>
                        <span class="version-date">${utils.formatDate(v.created)}</span>
                    </div>
                    ${v.note ? `<div class="version-note">${utils.escapeHtml(v.note)}</div>` : ''}
                    <div style="margin-top: 0.5rem;">
                        <button class="secondary-btn" onclick="editor.restoreVersion(${v.id})">Restore</button>
                    </div>
                </div>
            `).join('');
        }
        
        modal.classList.remove('hidden');
    }

    // Restore version
    async restoreVersion(versionId) {
        if (!confirm('Restore this version? Current changes will be saved as a new version.')) {
            return;
        }

        const transaction = db.db.transaction(['versions'], 'readonly');
        const store = transaction.objectStore('versions');
        const request = store.get(versionId);

        request.onsuccess = async () => {
            const version = request.result;
            if (!version) return;

            // Save current state as new version
            await this.saveVersion();

            // Restore old content
            this.textarea.value = version.content;
            await this.saveVersion();

            document.getElementById('version-modal').classList.add('hidden');
            utils.showToast('Version restored', 'success');
        };
    }

    // Apply type-specific formatting
    applyTypeFormatting() {
        const type = this.typeSelect.value;
        let placeholder = 'Start writing...';

        switch(type) {
            case 'lyrics':
                placeholder = '[Verse 1]\nWrite your lyrics here...\n\n[Chorus]\n...';
                break;
            case 'screenplay':
                placeholder = 'INT. LOCATION - DAY\n\nAction description here.\n\nCHARACTER\nDialogue here.';
                break;
            case 'musical':
                placeholder = 'ACT I\n\nScene 1\n\nAction and dialogue...\n\n[SONG: "Title"]\nLyrics here...';
                break;
            case 'prose':
                placeholder = 'Once upon a time...';
                break;
            case 'research':
                placeholder = '# Research Notes\n\nSource:\nDate:\n\nNotes:';
                break;
        }

        this.textarea.placeholder = placeholder;
    }

    // Insert template
    insertTemplate(template) {
        const pos = this.textarea.selectionStart;
        const before = this.textarea.value.substring(0, pos);
        const after = this.textarea.value.substring(pos);
        this.textarea.value = before + template + after;
        this.textarea.selectionStart = this.textarea.selectionEnd = pos + template.length;
        this.textarea.focus();
        this.isDirty = true;
        this.updateWordCount();
    }
}

// Initialize global editor instance
const editor = new Editor();
