// Utility functions for QuillVault

const utils = {
    // Format date
    formatDate(timestamp) {
        const date = new Date(timestamp);
        const now = new Date();
        const diff = now - date;
        const days = Math.floor(diff / (1000 * 60 * 60 * 24));

        if (days === 0) return 'Today';
        if (days === 1) return 'Yesterday';
        if (days < 7) return `${days} days ago`;
        
        return date.toLocaleDateString('en-US', { 
            month: 'short', 
            day: 'numeric', 
            year: date.getFullYear() !== now.getFullYear() ? 'numeric' : undefined 
        });
    },

    // Format file size
    formatSize(bytes) {
        if (bytes === 0) return '0 Bytes';
        const k = 1024;
        const sizes = ['Bytes', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i];
    },

    // Count words
    countWords(text) {
        if (!text) return 0;
        return text.trim().split(/\s+/).filter(word => word.length > 0).length;
    },

    // Generate preview
    generatePreview(text, maxLength = 150) {
        if (!text) return '';
        const clean = text.replace(/\s+/g, ' ').trim();
        if (clean.length <= maxLength) return clean;
        return clean.substring(0, maxLength) + '...';
    },

    // Truncate text
    truncate(text, maxLength) {
        if (!text || text.length <= maxLength) return text;
        return text.substring(0, maxLength) + '...';
    },

    // Escape HTML
    escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    },

    // Highlight search terms
    highlightText(text, query) {
        if (!query) return text;
        const regex = new RegExp(`(${query})`, 'gi');
        return text.replace(regex, '<span class="search-highlight">$1</span>');
    },

    // Auto-categorize based on content
    autoCategorize(filename, content) {
        const lower = filename.toLowerCase();
        const contentLower = content.toLowerCase();

        // Detect type
        let type = 'note';
        let project = '';
        let folder = '';

        // Type detection
        if (contentLower.includes('[verse') || contentLower.includes('[chorus')) {
            type = 'lyrics';
        } else if (contentLower.includes('int.') || contentLower.includes('ext.')) {
            type = 'screenplay';
        } else if (contentLower.includes('act ') && contentLower.includes('scene')) {
            type = 'musical';
        } else if (content.length > 1000 && !contentLower.includes('\n\n\n')) {
            type = 'prose';
        }

        // Project detection
        if (lower.includes('violet') || lower.includes('wonka') || lower.includes('blueberry')) {
            project = 'Blueberry';
            if (contentLower.includes('zine')) folder = 'Zines';
            else if (type === 'prose') folder = 'Stories';
            else if (type === 'research') folder = 'Research';
        } else if (lower.includes('lyric') || type === 'lyrics') {
            project = 'Music';
            folder = 'Lyrics';
        } else if (lower.includes('musical') || type === 'musical') {
            project = 'Musicals';
            if (lower.includes('script')) folder = 'Scripts';
            else if (lower.includes('song')) folder = 'Song Lists';
        } else if (lower.includes('script') || type === 'screenplay') {
            project = 'Scripts';
        } else if (lower.includes('research') || type === 'research') {
            project = 'Research';
            folder = 'Sources';
        }

        // Extract tags from content
        const tags = [];
        const tagRegex = /#(\w+)/g;
        let match;
        while ((match = tagRegex.exec(content)) !== null) {
            tags.push(match[1]);
        }

        return { type, project, folder, tags };
    },

    // Detect file type from extension
    getFileType(filename) {
        const ext = filename.split('.').pop().toLowerCase();
        const types = {
            txt: 'text',
            md: 'markdown',
            json: 'json',
            jsonl: 'jsonl',
            html: 'html',
            htm: 'html',
            pdf: 'pdf',
            docx: 'docx',
            fountain: 'screenplay',
            srt: 'subtitles',
            vtt: 'subtitles',
            csv: 'csv'
        };
        return types[ext] || 'unknown';
    },

    // Generate unique ID
    generateId() {
        return Date.now().toString(36) + Math.random().toString(36).substr(2);
    },

    // Parse tags from string
    parseTags(tagString) {
        if (!tagString) return [];
        return tagString.split(',').map(t => t.trim()).filter(t => t.length > 0);
    },

    // Debounce function
    debounce(func, wait) {
        let timeout;
        return function executedFunction(...args) {
            const later = () => {
                clearTimeout(timeout);
                func(...args);
            };
            clearTimeout(timeout);
            timeout = setTimeout(later, wait);
        };
    },

    // Download file
    downloadFile(filename, content, type = 'text/plain') {
        const blob = new Blob([content], { type });
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = filename;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(url);
    },

    // Read file as text
    async readFileAsText(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = (e) => resolve(e.target.result);
            reader.onerror = reject;
            reader.readAsText(file);
        });
    },

    // Read file as array buffer
    async readFileAsArrayBuffer(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();
            reader.onload = (e) => resolve(e.target.result);
            reader.onerror = reject;
            reader.readAsArrayBuffer(file);
        });
    },

    // Toast notification
    showToast(message, type = 'info') {
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;
        toast.textContent = message;
        toast.style.cssText = `
            position: fixed;
            bottom: calc(4rem + env(safe-area-inset-bottom));
            left: 50%;
            transform: translateX(-50%);
            background: ${type === 'error' ? '#ef4444' : type === 'success' ? '#10b981' : '#6366f1'};
            color: white;
            padding: 1rem 1.5rem;
            border-radius: 0.5rem;
            box-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.3);
            z-index: 10000;
            animation: slideUp 0.3s ease;
        `;
        document.body.appendChild(toast);
        setTimeout(() => {
            toast.style.animation = 'slideDown 0.3s ease';
            setTimeout(() => document.body.removeChild(toast), 300);
        }, 3000);
    }
};

// Add animations
const style = document.createElement('style');
style.textContent = `
    @keyframes slideUp {
        from {
            transform: translate(-50%, 100%);
            opacity: 0;
        }
        to {
            transform: translate(-50%, 0);
            opacity: 1;
        }
    }
    @keyframes slideDown {
        from {
            transform: translate(-50%, 0);
            opacity: 1;
        }
        to {
            transform: translate(-50%, 100%);
            opacity: 0;
        }
    }
`;
document.head.appendChild(style);
