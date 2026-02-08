// Tools module for file operations

class Tools {
    constructor() {
        this.initEventListeners();
    }

    initEventListeners() {
        document.getElementById('converter-tool')?.addEventListener('click', () => this.showConverter());
        document.getElementById('splitter-tool')?.addEventListener('click', () => this.showSplitter());
        document.getElementById('export-tool')?.addEventListener('click', () => this.showExporter());
        document.getElementById('backup-tool')?.addEventListener('click', () => this.showBackup());
    }

    // Show converter interface
    showConverter() {
        const content = `
            <div class="tool-interface">
                <h3>File Converter</h3>
                <p>Convert JSON/HTML files to Markdown</p>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Select files to convert:</label>
                    <input type="file" id="converter-input" multiple accept=".json,.html,.htm">
                </div>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Output format:</label>
                    <select id="converter-format" class="filter-select">
                        <option value="markdown">Markdown</option>
                        <option value="json">JSON</option>
                        <option value="txt">Plain Text</option>
                    </select>
                </div>
                
                <div style="margin-top: 1rem;">
                    <button class="primary-btn" onclick="tools.runConverter()">Convert</button>
                </div>
                
                <div id="converter-output" style="margin-top: 1rem;"></div>
            </div>
        `;
        
        this.showToolModal('File Converter', content);
    }

    async runConverter() {
        const input = document.getElementById('converter-input');
        const format = document.getElementById('converter-format').value;
        const output = document.getElementById('converter-output');

        if (!input.files.length) {
            utils.showToast('Please select files', 'error');
            return;
        }

        output.innerHTML = '<p>Converting...</p>';

        for (const file of input.files) {
            try {
                const text = await utils.readFileAsText(file);
                let converted = '';
                let extension = format === 'markdown' ? 'md' : format;

                if (file.name.endsWith('.json')) {
                    if (format === 'markdown') {
                        converted = parser.jsonToMarkdown(text);
                    } else if (format === 'txt') {
                        const json = JSON.parse(text);
                        converted = JSON.stringify(json, null, 2);
                    } else {
                        converted = text;
                    }
                } else if (file.name.endsWith('.html') || file.name.endsWith('.htm')) {
                    if (format === 'markdown') {
                        converted = parser.htmlToMarkdown(text);
                    } else if (format === 'txt') {
                        const tempDiv = document.createElement('div');
                        tempDiv.innerHTML = text;
                        converted = tempDiv.textContent;
                    } else {
                        converted = text;
                    }
                }

                const filename = file.name.replace(/\.[^/.]+$/, '') + '.' + extension;
                utils.downloadFile(filename, converted);
            } catch (error) {
                console.error('Conversion error:', error);
                output.innerHTML += `<p style="color: var(--danger);">Failed to convert ${file.name}</p>`;
            }
        }

        output.innerHTML = '<p style="color: var(--success);">Conversion complete!</p>';
        utils.showToast('Files converted', 'success');
    }

    // Show splitter interface
    showSplitter() {
        const content = `
            <div class="tool-interface">
                <h3>File Splitter</h3>
                <p>Split large files into smaller chunks</p>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Select file to split:</label>
                    <input type="file" id="splitter-input" accept=".txt,.md,.json,.html">
                </div>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Chunk size:</label>
                    <select id="splitter-size" class="filter-select">
                        <option value="262144">256 KB</option>
                        <option value="524288" selected>512 KB</option>
                        <option value="1048576">1 MB</option>
                        <option value="2097152">2 MB</option>
                    </select>
                </div>
                
                <div style="margin-top: 1rem;">
                    <button class="primary-btn" onclick="tools.runSplitter()">Split File</button>
                </div>
                
                <div id="splitter-output" style="margin-top: 1rem;"></div>
            </div>
        `;
        
        this.showToolModal('File Splitter', content);
    }

    async runSplitter() {
        const input = document.getElementById('splitter-input');
        const size = parseInt(document.getElementById('splitter-size').value);
        const output = document.getElementById('splitter-output');

        if (!input.files.length) {
            utils.showToast('Please select a file', 'error');
            return;
        }

        const file = input.files[0];
        output.innerHTML = '<p>Splitting...</p>';

        try {
            const content = await utils.readFileAsText(file);
            const chunks = parser.splitIntoChunks(content, size);
            
            const basename = file.name.replace(/\.[^/.]+$/, '');
            const extension = file.name.split('.').pop();

            chunks.forEach((chunk, index) => {
                const filename = `${basename}_part${index + 1}.${extension}`;
                utils.downloadFile(filename, chunk);
            });

            output.innerHTML = `
                <p style="color: var(--success);">
                    Split into ${chunks.length} chunks!
                </p>
            `;
            utils.showToast(`Split into ${chunks.length} files`, 'success');
        } catch (error) {
            console.error('Split error:', error);
            output.innerHTML = '<p style="color: var(--danger);">Failed to split file</p>';
            utils.showToast('Failed to split file', 'error');
        }
    }

    // Show exporter interface
    showExporter() {
        const content = `
            <div class="tool-interface">
                <h3>Bulk Export</h3>
                <p>Export multiple documents at once</p>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Export format:</label>
                    <select id="export-format" class="filter-select">
                        <option value="markdown">Markdown</option>
                        <option value="json">JSON</option>
                        <option value="txt">Plain Text</option>
                    </select>
                </div>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Filter by:</label>
                    <select id="export-project" class="filter-select">
                        <option value="">All Projects</option>
                    </select>
                </div>
                
                <div style="margin-top: 1rem;">
                    <button class="primary-btn" onclick="tools.runBulkExport()">Export</button>
                </div>
                
                <div id="export-output" style="margin-top: 1rem;"></div>
            </div>
        `;
        
        this.showToolModal('Bulk Export', content);
        
        // Populate projects
        db.getAllProjects().then(projects => {
            const select = document.getElementById('export-project');
            projects.forEach(p => {
                const option = document.createElement('option');
                option.value = p.name;
                option.textContent = p.name;
                select.appendChild(option);
            });
        });
    }

    async runBulkExport() {
        const format = document.getElementById('export-format').value;
        const project = document.getElementById('export-project').value;
        const output = document.getElementById('export-output');

        output.innerHTML = '<p>Exporting...</p>';

        try {
            let docs = await db.getAllDocuments();
            
            if (project) {
                docs = docs.filter(d => d.project === project);
            }

            if (docs.length === 0) {
                output.innerHTML = '<p style="color: var(--warning);">No documents to export</p>';
                return;
            }

            // Create a combined export
            let combined = '';
            
            docs.forEach(doc => {
                combined += `# ${doc.title}\n\n`;
                combined += `**Project:** ${doc.project || 'None'}\n`;
                combined += `**Type:** ${doc.type}\n`;
                combined += `**Status:** ${doc.status}\n`;
                if (doc.tags && doc.tags.length > 0) {
                    combined += `**Tags:** ${doc.tags.join(', ')}\n`;
                }
                combined += `\n---\n\n`;
                combined += doc.content;
                combined += `\n\n\n`;
            });

            const timestamp = new Date().toISOString().split('T')[0];
            const filename = `quillvault-export-${project || 'all'}-${timestamp}.${format === 'markdown' ? 'md' : format}`;
            
            utils.downloadFile(filename, combined);

            output.innerHTML = `
                <p style="color: var(--success);">
                    Exported ${docs.length} documents!
                </p>
            `;
            utils.showToast('Export complete', 'success');
        } catch (error) {
            console.error('Export error:', error);
            output.innerHTML = '<p style="color: var(--danger);">Export failed</p>';
            utils.showToast('Export failed', 'error');
        }
    }

    // Show backup interface
    showBackup() {
        const content = `
            <div class="tool-interface">
                <h3>Backup & Restore</h3>
                <p>Create full vault backups or restore from backup</p>
                
                <div style="margin-top: 1rem;">
                    <button class="primary-btn" onclick="tools.createBackup()" style="width: 100%;">
                        Create Backup
                    </button>
                </div>
                
                <div style="margin-top: 1rem;">
                    <label style="display: block; margin-bottom: 0.5rem;">Restore from backup:</label>
                    <input type="file" id="restore-input" accept=".json">
                    <button class="secondary-btn" onclick="tools.restoreBackup()" style="width: 100%; margin-top: 0.5rem;">
                        Restore Backup
                    </button>
                </div>
                
                <div id="backup-output" style="margin-top: 1rem;"></div>
            </div>
        `;
        
        this.showToolModal('Backup & Restore', content);
    }

    async createBackup() {
        const output = document.getElementById('backup-output');
        output.innerHTML = '<p>Creating backup...</p>';

        try {
            const backup = await db.exportAll();
            const timestamp = new Date().toISOString().split('T')[0];
            const filename = `quillvault-backup-${timestamp}.json`;
            
            utils.downloadFile(filename, JSON.stringify(backup, null, 2), 'application/json');

            output.innerHTML = '<p style="color: var(--success);">Backup created!</p>';
            utils.showToast('Backup created', 'success');
        } catch (error) {
            console.error('Backup error:', error);
            output.innerHTML = '<p style="color: var(--danger);">Backup failed</p>';
            utils.showToast('Backup failed', 'error');
        }
    }

    async restoreBackup() {
        const input = document.getElementById('restore-input');
        const output = document.getElementById('backup-output');

        if (!input.files.length) {
            utils.showToast('Please select a backup file', 'error');
            return;
        }

        if (!confirm('Restore from backup? This will replace all current data.')) {
            return;
        }

        output.innerHTML = '<p>Restoring...</p>';

        try {
            const text = await utils.readFileAsText(input.files[0]);
            const backup = JSON.parse(text);
            
            await db.importAll(backup);
            await vault.loadDocuments();

            output.innerHTML = '<p style="color: var(--success);">Backup restored!</p>';
            utils.showToast('Backup restored', 'success');
            
            // Close modal and refresh
            setTimeout(() => {
                document.getElementById('tool-modal')?.remove();
            }, 1500);
        } catch (error) {
            console.error('Restore error:', error);
            output.innerHTML = '<p style="color: var(--danger);">Restore failed</p>';
            utils.showToast('Restore failed', 'error');
        }
    }

    // Show tool modal
    showToolModal(title, content) {
        // Remove existing modal if any
        document.getElementById('tool-modal')?.remove();

        const modal = document.createElement('div');
        modal.id = 'tool-modal';
        modal.className = 'modal';
        modal.innerHTML = `
            <div class="modal-content">
                <div class="modal-header">
                    <h3>${title}</h3>
                    <button class="close-btn" onclick="document.getElementById('tool-modal').remove()">×</button>
                </div>
                <div style="padding: 1.5rem; overflow-y: auto; max-height: 60vh;">
                    ${content}
                </div>
            </div>
        `;

        document.body.appendChild(modal);
    }
}

// Initialize global tools instance
const tools = new Tools();
