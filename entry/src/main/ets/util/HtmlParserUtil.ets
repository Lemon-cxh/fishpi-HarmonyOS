/**
 * HTML 解析工具
 * 将 HTML 内容解析为结构化的内容片段，用于自定义渲染
 */

import { convertEmoji } from './EmojiUtil';

/**
 * 内容片段类型
 */
export interface ContentSegment {
  type: 'text' | 'image';
  content?: string;        // 文本内容
  imageUrl?: string;       // 图片URL
}

/**
 * 解析 HTML 内容，提取文本和图片
 * 
 * @param html HTML 内容
 * @returns 内容片段数组
 */
export function parseHtmlContent(html: string): ContentSegment[] {
  if (!html) {
    return [];
  }

  const segments: ContentSegment[] = [];
  
  // 处理图片：提取图片URL，用占位符替换
  const imageUrls: string[] = [];
  let processed = html.replace(/<img[^>]+src=["']([^"']+)["'][^>]*>/gi, (match: string, url: string): string => {
    imageUrls.push(url);
    return "[[IMAGE_" + (imageUrls.length - 1).toString() + "]]";
  });

  // 移除其他 HTML 标签，保留内容
  // 处理 <p> 标签：替换为换行
  processed = processed.replace(/<p[^>]*>/gi, '');
  processed = processed.replace(/<\/p>/gi, '\n');
  
  // 处理 <br> 标签
  processed = processed.replace(/<br\s*\/?>/gi, '\n');
  
  // 处理 <div> 标签
  processed = processed.replace(/<div[^>]*>/gi, '');
  processed = processed.replace(/<\/div>/gi, '\n');
  
  // 移除其他标签，保留内容
  processed = processed.replace(/<[^>]+>/g, '');
  
  // 解码 HTML 实体
  processed = decodeHtmlEntities(processed);
  
  // 处理表情符号
  processed = convertEmoji(processed);

  // 分割文本和图片占位符
  const parts = processed.split(/(\[\[IMAGE_\d+\]\])/);
  
  for (const part of parts) {
    if (!part || part.trim() === '') {
      continue;
    }
    
    // 检查是否是图片占位符
    const imageMatch = part.match(/\[\[IMAGE_(\d+)\]\]/);
    if (imageMatch) {
      const index = parseInt(imageMatch[1], 10);
      if (index < imageUrls.length) {
        segments.push({
          type: 'image',
          imageUrl: imageUrls[index]
        });
      }
    } else {
      // 文本内容
      segments.push({
        type: 'text',
        content: part
      });
    }
  }

  return segments;
}

/**
 * HTML 实体映射表
 */
const HTML_ENTITY_MAP: Record<string, string> = {
  '&nbsp;': ' ',
  '&lt;': '<',
  '&gt;': '>',
  '&amp;': '&',
  '&quot;': '"',
  '&apos;': "'",
  '&#39;': "'",
  '&copy;': '©',
  '&reg;': '®',
  '&trade;': '™',
  '&times;': '×',
  '&divide;': '÷',
  '&plusmn;': '±',
  '&deg;': '°',
  '&para;': '¶',
  '&sect;': '§',
  '&bull;': '•',
  '&hellip;': '…',
  '&mdash;': '—',
  '&ndash;': '–',
  '&lsquo;': '\u2018',
  '&rsquo;': '\u2019',
  '&ldquo;': '"',
  '&rdquo;': '"',
  '&euro;': '€',
  '&pound;': '£',
  '&yen;': '¥',
  '&cent;': '¢',
  '&frac12;': '½',
  '&frac14;': '¼',
  '&frac34;': '¾'
};

/**
 * 解码 HTML 实体
 */
export function decodeHtmlEntities(text: string): string {
  if (!text) {
    return text;
  }

  let result = text;

  // 处理数字实体 &#123; 格式
  result = result.replace(/&#(\d+);/g, (match: string, code: string) => {
    const charCode = parseInt(code, 10);
    if (charCode > 0 && charCode < 65536) {
      return String.fromCharCode(charCode);
    }
    return match;
  });

  // 处理十六进制实体 &#x1F600; 格式
  result = result.replace(/&#x([0-9a-fA-F]+);/g, (match: string, code: string) => {
    const charCode = parseInt(code, 16);
    if (charCode > 0 && charCode < 65536) {
      return String.fromCharCode(charCode);
    }
    return match;
  });

  // 处理命名实体
  const entities: string[] = [
    '&nbsp;', '&lt;', '&gt;', '&amp;', '&quot;', '&apos;', '&#39;',
    '&copy;', '&reg;', '&trade;', '&times;', '&divide;', '&plusmn;', '&deg;',
    '&para;', '&sect;', '&bull;', '&hellip;', '&mdash;', '&ndash;',
    '&lsquo;', '&rsquo;', '&ldquo;', '&rdquo;',
    '&euro;', '&pound;', '&yen;', '&cent;', '&frac12;', '&frac14;', '&frac34;'
  ];
  for (let i = 0; i < entities.length; i++) {
    const entity = entities[i];
    result = result.split(entity).join(HTML_ENTITY_MAP[entity]);
  }

  return result;
}


