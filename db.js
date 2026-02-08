// QuillVault Database Layer - IndexedDB for offline-first storage

class QuillDB {
    constructor() {
        this.dbName = 'QuillVaultDB';
        this.version = 1;
        this.db = null;
    }

    async init() {
        return new Promise((resolve, reject) => {
            const request = indexedDB.open(this.dbName, this.version);

            request.onerror = () => reject(request.error);
            request.onsuccess = () => {
                this.db = request.result;
                resolve(this.db);
            };

            request.onupgradeneeded = (event) => {
                const db = event.target.result;

                // Documents store
                if (!db.objectStoreNames.contains('documents')) {
                    const docStore = db.createObjectStore('documents', { 
                        keyPath: 'id', 
                        autoIncrement: true 
                    });
                    docStore.createIndex('title', 'title', { unique: false });
                    docStore.createIndex('project', 'project', { unique: false });
                    docStore.createIndex('type', 'type', { unique: false });
                    docStore.createIndex('status', 'status', { unique: false });
                    docStore.createIndex('created', 'created', { unique: false });
                    docStore.createIndex('updated', 'updated', { unique: false });
                }

                // Versions store
                if (!db.objectStoreNames.contains('versions')) {
                    const versionStore = db.createObjectStore('versions', { 
                        keyPath: 'id', 
                        autoIncrement: true 
                    });
                    versionStore.createIndex('docId', 'docId', { unique: false });
                    versionStore.createIndex('versionNumber', 'versionNumber', { unique: false });
                    versionStore.createIndex('created', 'created', { unique: false });
                }

                // Projects store
                if (!db.objectStoreNames.contains('projects')) {
                    const projectStore = db.createObjectStore('projects', { 
                        keyPath: 'id', 
                        autoIncrement: true 
                    });
                    projectStore.createIndex('name', 'name', { unique: true });
                }

                // Settings store
                if (!db.objectStoreNames.contains('settings')) {
                    db.createObjectStore('settings', { keyPath: 'key' });
                }
            };
        });
    }

    // Document operations
    async addDocument(doc) {
        const timestamp = Date.now();
        const document = {
            ...doc,
            created: doc.created || timestamp,
            updated: timestamp,
            version: 1
        };

        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['documents'], 'readwrite');
            const store = transaction.objectStore('documents');
            const request = store.add(document);

            request.onsuccess = () => {
                const docId = request.result;
                // Save first version
                this.addVersion(docId, document.content, 1, 'Initial version');
                resolve(docId);
            };
            request.onerror = () => reject(request.error);
        });
    }

    async updateDocument(id, updates) {
        const doc = await this.getDocument(id);
        if (!doc) throw new Error('Document not found');

        const updated = {
            ...doc,
            ...updates,
            updated: Date.now()
        };

        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['documents'], 'readwrite');
            const store = transaction.objectStore('documents');
            const request = store.put(updated);

            request.onsuccess = () => resolve(updated);
            request.onerror = () => reject(request.error);
        });
    }

    async getDocument(id) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['documents'], 'readonly');
            const store = transaction.objectStore('documents');
            const request = store.get(id);

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async getAllDocuments() {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['documents'], 'readonly');
            const store = transaction.objectStore('documents');
            const request = store.getAll();

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async deleteDocument(id) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['documents'], 'readwrite');
            const store = transaction.objectStore('documents');
            const request = store.delete(id);

            request.onsuccess = () => {
                // Delete all versions
                this.deleteVersionsByDocId(id);
                resolve();
            };
            request.onerror = () => reject(request.error);
        });
    }

    async searchDocuments(query, filters = {}) {
        const docs = await this.getAllDocuments();
        const lowerQuery = query.toLowerCase();

        return docs.filter(doc => {
            // Apply filters
            if (filters.project && doc.project !== filters.project) return false;
            if (filters.type && doc.type !== filters.type) return false;
            if (filters.status && doc.status !== filters.status) return false;

            // Search in title, content, and tags
            const searchText = [
                doc.title,
                doc.content,
                ...(doc.tags || [])
            ].join(' ').toLowerCase();

            return searchText.includes(lowerQuery);
        });
    }

    // Version operations
    async addVersion(docId, content, versionNumber, note = '') {
        const version = {
            docId,
            content,
            versionNumber,
            note,
            created: Date.now()
        };

        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['versions'], 'readwrite');
            const store = transaction.objectStore('versions');
            const request = store.add(version);

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async getVersionsByDocId(docId) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['versions'], 'readonly');
            const store = transaction.objectStore('versions');
            const index = store.index('docId');
            const request = index.getAll(docId);

            request.onsuccess = () => {
                const versions = request.result;
                versions.sort((a, b) => b.versionNumber - a.versionNumber);
                resolve(versions);
            };
            request.onerror = () => reject(request.error);
        });
    }

    async deleteVersionsByDocId(docId) {
        const versions = await this.getVersionsByDocId(docId);
        const transaction = this.db.transaction(['versions'], 'readwrite');
        const store = transaction.objectStore('versions');

        versions.forEach(version => {
            store.delete(version.id);
        });
    }

    // Project operations
    async addProject(name) {
        const project = { name, created: Date.now() };

        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['projects'], 'readwrite');
            const store = transaction.objectStore('projects');
            const request = store.add(project);

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async getAllProjects() {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['projects'], 'readonly');
            const store = transaction.objectStore('projects');
            const request = store.getAll();

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async deleteProject(id) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['projects'], 'readwrite');
            const store = transaction.objectStore('projects');
            const request = store.delete(id);

            request.onsuccess = () => resolve();
            request.onerror = () => reject(request.error);
        });
    }

    // Settings operations
    async getSetting(key) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['settings'], 'readonly');
            const store = transaction.objectStore('settings');
            const request = store.get(key);

            request.onsuccess = () => resolve(request.result?.value);
            request.onerror = () => reject(request.error);
        });
    }

    async setSetting(key, value) {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['settings'], 'readwrite');
            const store = transaction.objectStore('settings');
            const request = store.put({ key, value });

            request.onsuccess = () => resolve();
            request.onerror = () => reject(request.error);
        });
    }

    // Storage calculation
    async estimateStorage() {
        if ('storage' in navigator && 'estimate' in navigator.storage) {
            return await navigator.storage.estimate();
        }
        return { usage: 0, quota: 0 };
    }

    // Export/Backup
    async exportAll() {
        const [documents, projects, versions] = await Promise.all([
            this.getAllDocuments(),
            this.getAllProjects(),
            this.getAllVersions()
        ]);

        return {
            version: this.version,
            exported: Date.now(),
            documents,
            projects,
            versions
        };
    }

    async getAllVersions() {
        return new Promise((resolve, reject) => {
            const transaction = this.db.transaction(['versions'], 'readonly');
            const store = transaction.objectStore('versions');
            const request = store.getAll();

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);
        });
    }

    async importAll(data) {
        // Clear existing data
        await this.clearAll();

        // Import new data
        const docTransaction = this.db.transaction(['documents'], 'readwrite');
        const docStore = docTransaction.objectStore('documents');
        data.documents.forEach(doc => docStore.add(doc));

        const projTransaction = this.db.transaction(['projects'], 'readwrite');
        const projStore = projTransaction.objectStore('projects');
        data.projects.forEach(proj => projStore.add(proj));

        const verTransaction = this.db.transaction(['versions'], 'readwrite');
        const verStore = verTransaction.objectStore('versions');
        data.versions.forEach(ver => verStore.add(ver));
    }

    async clearAll() {
        const transaction = this.db.transaction(['documents', 'projects', 'versions'], 'readwrite');
        transaction.objectStore('documents').clear();
        transaction.objectStore('projects').clear();
        transaction.objectStore('versions').clear();
    }
}

// Initialize global database instance
const db = new QuillDB();
