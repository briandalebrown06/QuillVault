// Main app initialization and orchestration

class App {
    constructor() {
        this.initialized = false;
    }

    async init() {
        try {
            // Show loading screen
            const loadingScreen = document.getElementById('loading-screen');
            const mainApp = document.getElementById('main-app');

            // Initialize database
            await db.init();

            // Initialize default projects if none exist
            await this.initializeDefaultProjects();

            // Load vault
            await vault.loadDocuments();

            // Set up tab navigation
            this.setupTabs();

            // Set up search
            this.setupSearch();

            // Set up settings
            this.setupSettings();

            // Set up import/export
            this.setupImport();

            // Update storage display
            await this.updateStorageDisplay();

            // Hide loading, show app
            loadingScreen.classList.add('hidden');
            mainApp.classList.remove('hidden');

            this.initialized = true;

            // Register service worker for PWA
            this.registerServiceWorker();

        } catch (error) {
            console.error('App initialization error:', error);
            alert('Failed to initialize app: ' + error.message);
        }
    }

    async initializeDefaultProjects() {
        const projects = await db.getAllProjects();
        
        if (projects.length === 0) {
            const defaultProjects = [
                'Blueberry',
                'Musicals',
                'Music',
                'Scripts',
                'Research',
                'Personal'
            ];

            for (const name of defaultProjects) {
                await db.addProject(name);
            }

            // Reload projects in editor
            const projectSelect = document.getElementById('doc-project');
            projectSelect.innerHTML = '<option value="">Select Project</option>' +
                defaultProjects.map(p => `<option value="${p}">${p}</option>`).join('');
        } else {
            // Load existing projects into editor
            const projectSelect = document.getElementById('doc-project');
            projectSelect.innerHTML = '<option value="">Select Project</option>' +
                projects.map(p => `<option value="${p.name}">${p.name}</option>`).join('');
        }
    }

    setupTabs() {
        const tabBtns = document.querySelectorAll('.tab-btn');
        const tabContents = document.querySelectorAll('.tab-content');

        tabBtns.forEach(btn => {
            btn.addEventListener('click', () => {
                const tab = btn.dataset.tab;

                // Update active states
                tabBtns.forEach(b => b.classList.remove('active'));
                tabContents.forEach(c => c.classList.remove('active'));

                btn.classList.add('active');
                document.getElementById(`${tab}-tab`).classList.add('active');

                // Refresh content if needed
                if (tab === 'vault') {
                    vault.applyFilters();
                }
            });
        });
    }

    setupSearch() {
        const searchBtn = document.getElementById('search-btn');
        const searchModal = document.getElementById('search-modal');
        const searchInput = document.getElementById('search-input');
        const searchResults = document.getElementById('search-results');
        const closeSearch = document.getElementById('close-search');

        searchBtn.addEventListener('click', () => {
            searchModal.classList.remove('hidden');
            searchInput.focus();
        });

        closeSearch.addEventListener('click', () => {
            searchModal.classList.add('hidden');
            searchInput.value = '';
            searchResults.innerHTML = '';
        });

        // Close on backdrop click
        searchModal.addEventListener('click', (e) => {
            if (e.target === searchModal) {
                searchModal.classList.add('hidden');
            }
        });

        // Search with debounce
        const debouncedSearch = utils.debounce(async (query) => {
            if (!query.trim()) {
                searchResults.innerHTML = '';
                return;
            }

            const results = await db.searchDocuments(query);

            if (results.length === 0) {
                searchResults.innerHTML = '<p class="empty-state">No results found</p>';
                return;
            }

            searchResults.innerHTML = results.slice(0, 10).map(doc => {
                const snippet = utils.generatePreview(doc.content, 150);
                const highlighted = utils.highlightText(snippet, query);

                return `
                    <div class="search-result" data-doc-id="${doc.id}">
                        <div class="search-result-title">${utils.escapeHtml(doc.title)}</div>
                        <div class="search-result-snippet">${highlighted}</div>
                        <div style="font-size: 0.75rem; color: var(--text-muted); margin-top: 0.5rem;">
                            ${doc.project || 'No project'} • ${doc.type} • ${utils.formatDate(doc.updated)}
                        </div>
                    </div>
                `;
            }).join('');

            // Add click handlers
            searchResults.querySelectorAll('.search-result').forEach(result => {
                result.addEventListener('click', () => {
                    const docId = parseInt(result.dataset.docId);
                    editor.loadDocument(docId);
                    searchModal.classList.add('hidden');
                    searchInput.value = '';
                    searchResults.innerHTML = '';
                });
            });
        }, 300);

        searchInput.addEventListener('input', (e) => {
            debouncedSearch(e.target.value);
        });
    }

    setupSettings() {
        const settingsBtn = document.getElementById('settings-btn');
        const settingsModal = document.getElementById('settings-modal');
        const closeSettings = document.getElementById('close-settings');
        const addProjectBtn = document.getElementById('add-project-btn');

        settingsBtn.addEventListener('click', async () => {
            settingsModal.classList.remove('hidden');
            await this.loadSettingsContent();
        });

        closeSettings.addEventListener('click', () => {
            settingsModal.classList.add('hidden');
        });

        settingsModal.addEventListener('click', (e) => {
            if (e.target === settingsModal) {
                settingsModal.classList.add('hidden');
            }
        });

        addProjectBtn.addEventListener('click', async () => {
            const name = prompt('Project name:');
            if (name && name.trim()) {
                try {
                    await db.addProject(name.trim());
                    await vault.updateProjectFilter();
                    await this.loadSettingsContent();
                    await this.initializeDefaultProjects();
                    utils.showToast('Project added', 'success');
                } catch (error) {
                    utils.showToast('Failed to add project', 'error');
                }
            }
        });
    }

    async loadSettingsContent() {
        const projectList = document.getElementById('project-list');
        const projects = await db.getAllProjects();

        projectList.innerHTML = projects.map(p => `
            <div class="project-item">
                <span>${utils.escapeHtml(p.name)}</span>
                <button class="project-delete" onclick="app.deleteProject(${p.id})">Delete</button>
            </div>
        `).join('');

        await this.updateStorageDisplay();
    }

    async deleteProject(id) {
        if (!confirm('Delete this project? Documents will not be deleted.')) {
            return;
        }

        try {
            await db.deleteProject(id);
            await vault.updateProjectFilter();
            await this.loadSettingsContent();
            await this.initializeDefaultProjects();
            utils.showToast('Project deleted', 'success');
        } catch (error) {
            utils.showToast('Failed to delete project', 'error');
        }
    }

    async updateStorageDisplay() {
        const storageUsed = document.getElementById('storage-used');
        const estimate = await db.estimateStorage();
        
        if (estimate.usage && estimate.quota) {
            const usedMB = (estimate.usage / (1024 * 1024)).toFixed(2);
            const quotaMB = (estimate.quota / (1024 * 1024)).toFixed(2);
            const percentage = ((estimate.usage / estimate.quota) * 100).toFixed(1);
            storageUsed.textContent = `${usedMB} MB / ${quotaMB} MB (${percentage}%)`;
        } else {
            storageUsed.textContent = 'Unknown';
        }
    }

    setupImport() {
        const importModal = document.getElementById('import-modal');
        const closeImport = document.getElementById('close-import');
        const dropZone = document.getElementById('drop-zone');
        const fileInput = document.getElementById('file-input');

        closeImport.addEventListener('click', () => {
            importModal.classList.add('hidden');
        });

        importModal.addEventListener('click', (e) => {
            if (e.target === importModal) {
                importModal.classList.add('hidden');
            }
        });

        // Drop zone
        dropZone.addEventListener('click', () => {
            fileInput.click();
        });

        dropZone.addEventListener('dragover', (e) => {
            e.preventDefault();
            dropZone.style.borderColor = 'var(--accent)';
            dropZone.style.background = 'var(--bg-tertiary)';
        });

        dropZone.addEventListener('dragleave', () => {
            dropZone.style.borderColor = '';
            dropZone.style.background = '';
        });

        dropZone.addEventListener('drop', async (e) => {
            e.preventDefault();
            dropZone.style.borderColor = '';
            dropZone.style.background = '';
            
            const files = Array.from(e.dataTransfer.files);
            if (files.length > 0) {
                await vault.importFiles(files);
            }
        });

        fileInput.addEventListener('change', async (e) => {
            const files = Array.from(e.target.files);
            if (files.length > 0) {
                await vault.importFiles(files);
            }
            fileInput.value = '';
        });
    }

    registerServiceWorker() {
        if ('serviceWorker' in navigator) {
            navigator.serviceWorker.register('sw.js').catch(err => {
                console.log('Service worker registration failed:', err);
            });
        }
    }

    // Close version modal
    setupVersionModal() {
        const closeVersion = document.getElementById('close-version');
        const versionModal = document.getElementById('version-modal');

        closeVersion.addEventListener('click', () => {
            versionModal.classList.add('hidden');
        });

        versionModal.addEventListener('click', (e) => {
            if (e.target === versionModal) {
                versionModal.classList.add('hidden');
            }
        });
    }
}

// Initialize app when DOM is ready
const app = new App();

document.addEventListener('DOMContentLoaded', () => {
    app.init();
    app.setupVersionModal();
});

// Make app instance global for debugging
window.app = app;
window.vault = vault;
window.editor = editor;
window.tools = tools;
window.db = db;
