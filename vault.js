// Vault (library) functionality

class Vault {
    constructor() {
        this.documents = [];
        this.filteredDocs = [];
        this.currentFilters = {
            project: '',
            type: '',
            status: ''
        };
        this.initElements();
        this.initEventListeners();
    }

    initElements() {
        this.docList = document.getElementById('doc-list');
        this.projectFilter = document.getElementById('project-filter');
        this.typeFilter = document.getElementById('type-filter');
        this.statusFilter = document.getElementById('status-filter');
        this.importBtn = document.getElementById('import-btn');
        this.newDocBtn = document.getElementById('new-doc-btn');
    }

    initEventListeners() {
        // Filter changes
        this.projectFilter.addEventListener('change', () => {
            this.currentFilters.project = this.projectFilter.value;
            this.applyFilters();
        });

        this.typeFilter.addEventListener('change', () => {
            this.currentFilters.type = this.typeFilter.value;
            this.applyFilters();
        });

        this.statusFilter.addEventListener('change', () => {
            this.currentFilters.status = this.statusFilter.value;
            this.applyFilters();
        });

        // Actions
        this.importBtn.addEventListener('click', () => this.showImportModal());
        this.newDocBtn.addEventListener('click', () => editor.newDocument());
    }

    // Load all documents
    async loadDocuments() {
        try {
            this.documents = await db.getAllDocuments();
            this.documents.sort((a, b) => b.updated - a.updated);
            await this.updateProjectFilter();
            this.applyFilters();
        } catch (error) {
            console.error('Load documents error:', error);
            utils.showToast('Failed to load documents', 'error');
        }
    }

    // Update project filter dropdown
    async updateProjectFilter() {
        const projects = await db.getAllProjects();
        this.projectFilter.innerHTML = '<option value="">All Projects</option>' +
            projects.map(p => `<option value="${p.name}">${p.name}</option>`).join('');
    }

    // Apply filters
    applyFilters() {
        this.filteredDocs = this.documents.filter(doc => {
            if (this.currentFilters.project && doc.project !== this.currentFilters.project) {
                return false;
            }
            if (this.currentFilters.type && doc.type !== this.currentFilters.type) {
                return false;
            }
            if (this.currentFilters.status && doc.status !== this.currentFilters.status) {
                return false;
            }
            return true;
        });

        this.renderDocuments();
    }

    // Render document list
    renderDocuments() {
        if (this.filteredDocs.length === 0) {
            this.docList.innerHTML = `
                <div class="empty-state">
                    <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                        <path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"></path>
                        <path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"></path>
                    </svg>
                    <p>No documents found</p>
                    <button class="primary-btn" onclick="vault.showImportModal()">Import Files</button>
                </div>
            `;
            return;
        }

        this.docList.innerHTML = this.filteredDocs.map(doc => this.renderDocCard(doc)).join('');

        // Add click handlers
        this.docList.querySelectorAll('.doc-card').forEach(card => {
            card.addEventListener('click', (e) => {
                if (!e.target.closest('.doc-actions')) {
                    const docId = parseInt(card.dataset.docId);
                    editor.loadDocument(docId);
                }
            });
        });
    }

    // Render single document card
    renderDocCard(doc) {
        const preview = utils.generatePreview(doc.content, 100);
        const tags = doc.tags || [];
        
        return `
            <div class="doc-card" data-doc-id="${doc.id}">
                <div class="doc-card-header">
                    <div class="doc-title">${utils.escapeHtml(doc.title)}</div>
                    <div class="doc-type-badge">${doc.type}</div>
                </div>
                <div class="doc-meta">
                    ${doc.project ? `<span>📁 ${doc.project}</span>` : ''}
                    ${doc.folder ? `<span>/ ${doc.folder}</span>` : ''}
                    <span>v${doc.version || 1}</span>
                    <span>${utils.formatDate(doc.updated)}</span>
                </div>
                <div class="doc-preview">${utils.escapeHtml(preview)}</div>
                ${tags.length > 0 ? `
                    <div class="doc-tags">
                        ${tags.map(tag => `<span class="tag">${utils.escapeHtml(tag)}</span>`).join('')}
                    </div>
                ` : ''}
            </div>
        `;
    }

    // Show import modal
    showImportModal() {
        const modal = document.getElementById('import-modal');
        modal.classList.remove('hidden');
    }

    // Handle file import
    async importFiles(files) {
        const progress = document.getElementById('import-progress');
        const progressFill = document.getElementById('progress-fill');
        const dropZone = document.getElementById('drop-zone');

        dropZone.classList.add('hidden');
        progress.classList.remove('hidden');

        let imported = 0;
        const total = files.length;

        for (const file of files) {
            try {
                const parsed = await parser.parseFile(file);
                
                for (const doc of parsed) {
                    // Check if it's a backup
                    if (doc.isBackup) {
                        if (confirm('This appears to be a vault backup. Import all data? This will replace existing content.')) {
                            await db.importAll(doc.data);
                            utils.showToast('Backup imported', 'success');
                        }
                        continue;
                    }

                    // Auto-categorize
                    const auto = utils.autoCategorize(doc.filename || file.name, doc.content);
                    
                    // Create document
                    const docData = {
                        title: doc.title || file.name.replace(/\.[^/.]+$/, ''),
                        content: doc.content,
                        type: doc.type || auto.type,
                        project: doc.project || auto.project,
                        folder: doc.folder || auto.folder,
                        status: doc.status || 'draft',
                        tags: doc.tags || auto.tags
                    };

                    await db.addDocument(docData);
                }

                imported++;
                progressFill.style.width = `${(imported / total) * 100}%`;
            } catch (error) {
                console.error(`Failed to import ${file.name}:`, error);
                utils.showToast(`Failed to import ${file.name}`, 'error');
            }
        }

        // Reload documents
        await this.loadDocuments();

        // Close modal
        setTimeout(() => {
            document.getElementById('import-modal').classList.add('hidden');
            dropZone.classList.remove('hidden');
            progress.classList.add('hidden');
            progressFill.style.width = '0%';
            utils.showToast(`Imported ${imported} files`, 'success');
        }, 500);
    }

    // Search documents
    async search(query) {
        if (!query.trim()) {
            this.applyFilters();
            return;
        }

        try {
            const results = await db.searchDocuments(query, this.currentFilters);
            this.filteredDocs = results;
            this.renderDocuments();
        } catch (error) {
            console.error('Search error:', error);
            utils.showToast('Search failed', 'error');
        }
    }

    // Delete document
    async deleteDocument(docId) {
        if (!confirm('Delete this document? This cannot be undone.')) {
            return;
        }

        try {
            await db.deleteDocument(docId);
            await this.loadDocuments();
            utils.showToast('Document deleted', 'success');
        } catch (error) {
            console.error('Delete error:', error);
            utils.showToast('Failed to delete', 'error');
        }
    }

    // Export document
    async exportDocument(docId, format = 'md') {
        const doc = await db.getDocument(docId);
        if (!doc) return;

        const filename = `${doc.title}.${format}`;
        let content = doc.content;

        if (format === 'json') {
            content = JSON.stringify(doc, null, 2);
        }

        utils.downloadFile(filename, content);
        utils.showToast('Document exported', 'success');
    }

    // Bulk export
    async exportAll(format = 'zip') {
        const docs = await db.getAllDocuments();
        
        if (format === 'json') {
            const backup = await db.exportAll();
            const filename = `quillvault-backup-${Date.now()}.json`;
            utils.downloadFile(filename, JSON.stringify(backup, null, 2), 'application/json');
            utils.showToast('Backup created', 'success');
        } else {
            utils.showToast('Bulk export coming soon', 'info');
        }
    }
}

// Initialize global vault instance
const vault = new Vault();
