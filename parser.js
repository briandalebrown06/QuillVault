// File parser for different formats

const parser = {
    // Parse different file types
    async parseFile(file) {
        const fileType = utils.getFileType(file.name);
        
        try {
            switch(fileType) {
                case 'text':
                case 'markdown':
                    return await this.parseText(file);
                case 'json':
                    return await this.parseJSON(file);
                case 'jsonl':
                    return await this.parseJSONL(file);
                case 'html':
                    return await this.parseHTML(file);
                case 'pdf':
                    return await this.parsePDF(file);
                case 'csv':
                    return await this.parseCSV(file);
                default:
                    return await this.parseText(file);
            }
        } catch (error) {
            console.error('Parse error:', error);
            throw new Error(`Failed to parse ${file.name}: ${error.message}`);
        }
    },

    // Parse plain text
    async parseText(file) {
        const content = await utils.readFileAsText(file);
        return [{
            filename: file.name,
            content: content,
            size: file.size
        }];
    },

    // Parse JSON (including ChatGPT exports)
    async parseJSON(file) {
        const text = await utils.readFileAsText(file);
        const data = JSON.parse(text);
        
        // Check if it's a ChatGPT export
        if (Array.isArray(data) && data[0]?.mapping) {
            return this.parseChatGPTExport(data, file.name);
        }
        
        // Check if it's our own backup format
        if (data.version && data.documents) {
            return this.parseBackup(data);
        }
        
        // Generic JSON
        return [{
            filename: file.name,
            content: JSON.stringify(data, null, 2),
            size: file.size
        }];
    },

    // Parse ChatGPT export format
    parseChatGPTExport(conversations, filename) {
        const docs = [];
        
        conversations.forEach((conv, index) => {
            const messages = [];
            const mapping = conv.mapping;
            
            // Extract messages in order
            Object.values(mapping).forEach(node => {
                if (node.message && node.message.content) {
                    const role = node.message.author.role;
                    const content = node.message.content.parts.join('\n');
                    if (content.trim()) {
                        messages.push(`**${role}**: ${content}`);
                    }
                }
            });
            
            if (messages.length > 0) {
                const title = conv.title || `Conversation ${index + 1}`;
                docs.push({
                    filename: `${title}.md`,
                    content: messages.join('\n\n---\n\n'),
                    title: title,
                    type: 'chat',
                    size: messages.join('').length
                });
            }
        });
        
        return docs;
    },

    // Parse JSONL (line-delimited JSON)
    async parseJSONL(file) {
        const text = await utils.readFileAsText(file);
        const lines = text.split('\n').filter(line => line.trim());
        const items = lines.map(line => JSON.parse(line));
        
        // Group by conversation if possible
        const conversations = {};
        items.forEach(item => {
            const convId = item.conversation_id || 'default';
            if (!conversations[convId]) {
                conversations[convId] = [];
            }
            conversations[convId].push(item);
        });
        
        // Convert to documents
        return Object.entries(conversations).map(([convId, messages]) => {
            const content = messages.map(msg => 
                `**${msg.role || 'user'}**: ${msg.content || msg.text || JSON.stringify(msg)}`
            ).join('\n\n---\n\n');
            
            return {
                filename: `${convId}.md`,
                content: content,
                title: `Conversation ${convId}`,
                type: 'chat',
                size: content.length
            };
        });
    },

    // Parse HTML
    async parseHTML(file) {
        const html = await utils.readFileAsText(file);
        const parser = new DOMParser();
        const doc = parser.parseFromString(html, 'text/html');
        
        // Extract text content
        const content = doc.body.textContent || '';
        
        // Try to extract title
        const title = doc.querySelector('title')?.textContent || 
                     doc.querySelector('h1')?.textContent || 
                     file.name;
        
        return [{
            filename: file.name,
            content: content.trim(),
            title: title,
            size: file.size
        }];
    },

    // Parse CSV
    async parseCSV(file) {
        const text = await utils.readFileAsText(file);
        const lines = text.split('\n');
        
        // Simple CSV parsing (not handling quoted commas)
        const rows = lines.map(line => line.split(','));
        const headers = rows[0];
        
        // Convert to markdown table
        let markdown = '| ' + headers.join(' | ') + ' |\n';
        markdown += '| ' + headers.map(() => '---').join(' | ') + ' |\n';
        
        for (let i = 1; i < rows.length; i++) {
            if (rows[i].length === headers.length) {
                markdown += '| ' + rows[i].join(' | ') + ' |\n';
            }
        }
        
        return [{
            filename: file.name,
            content: markdown,
            size: file.size
        }];
    },

    // Parse PDF (basic text extraction)
    async parsePDF(file) {
        // Note: Full PDF parsing requires pdf.js library
        // For now, we'll just store the file info
        // In production, you'd load pdf.js and extract text
        
        return [{
            filename: file.name,
            content: `[PDF File: ${file.name}]\n\nNote: PDF text extraction requires additional processing. File stored for future implementation.`,
            size: file.size,
            type: 'pdf',
            isPDF: true
        }];
    },

    // Parse backup format
    parseBackup(data) {
        // This would be used when importing a full vault backup
        return {
            isBackup: true,
            data: data
        };
    },

    // Convert HTML to Markdown (basic)
    htmlToMarkdown(html) {
        let markdown = html;
        
        // Headers
        markdown = markdown.replace(/<h1[^>]*>(.*?)<\/h1>/gi, '# $1\n');
        markdown = markdown.replace(/<h2[^>]*>(.*?)<\/h2>/gi, '## $1\n');
        markdown = markdown.replace(/<h3[^>]*>(.*?)<\/h3>/gi, '### $1\n');
        
        // Bold and italic
        markdown = markdown.replace(/<strong[^>]*>(.*?)<\/strong>/gi, '**$1**');
        markdown = markdown.replace(/<b[^>]*>(.*?)<\/b>/gi, '**$1**');
        markdown = markdown.replace(/<em[^>]*>(.*?)<\/em>/gi, '*$1*');
        markdown = markdown.replace(/<i[^>]*>(.*?)<\/i>/gi, '*$1*');
        
        // Links
        markdown = markdown.replace(/<a[^>]*href="([^"]*)"[^>]*>(.*?)<\/a>/gi, '[$2]($1)');
        
        // Lists
        markdown = markdown.replace(/<li[^>]*>(.*?)<\/li>/gi, '- $1\n');
        markdown = markdown.replace(/<\/?[uo]l[^>]*>/gi, '\n');
        
        // Paragraphs
        markdown = markdown.replace(/<p[^>]*>(.*?)<\/p>/gi, '$1\n\n');
        markdown = markdown.replace(/<br\s*\/?>/gi, '\n');
        
        // Remove remaining HTML tags
        markdown = markdown.replace(/<[^>]*>/g, '');
        
        // Decode HTML entities
        const txt = document.createElement('textarea');
        txt.innerHTML = markdown;
        markdown = txt.value;
        
        return markdown.trim();
    },

    // Split large file into chunks
    splitIntoChunks(content, maxSize = 1024 * 500) { // 500KB chunks
        const chunks = [];
        let currentChunk = '';
        const lines = content.split('\n');
        
        for (const line of lines) {
            if ((currentChunk + line).length > maxSize) {
                if (currentChunk) {
                    chunks.push(currentChunk);
                }
                currentChunk = line + '\n';
            } else {
                currentChunk += line + '\n';
            }
        }
        
        if (currentChunk) {
            chunks.push(currentChunk);
        }
        
        return chunks;
    },

    // Convert JSON to Markdown
    jsonToMarkdown(json) {
        if (typeof json === 'string') {
            json = JSON.parse(json);
        }
        
        let markdown = '';
        
        function processValue(value, indent = '') {
            if (typeof value === 'object' && value !== null) {
                if (Array.isArray(value)) {
                    return value.map(item => processValue(item, indent + '  ')).join('\n');
                } else {
                    return Object.entries(value)
                        .map(([key, val]) => {
                            const formattedKey = key.replace(/_/g, ' ').replace(/\b\w/g, l => l.toUpperCase());
                            if (typeof val === 'object') {
                                return `${indent}**${formattedKey}:**\n${processValue(val, indent + '  ')}`;
                            } else {
                                return `${indent}**${formattedKey}:** ${val}`;
                            }
                        })
                        .join('\n');
                }
            }
            return `${indent}${value}`;
        }
        
        markdown = processValue(json);
        return markdown;
    }
};
