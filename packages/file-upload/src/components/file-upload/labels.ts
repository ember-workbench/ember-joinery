import {
  File as FileIcon,
  FileArchive,
  FileAudio,
  FileImage,
  FileSpreadsheet,
  FileText,
  FileVideo,
} from 'lucide'
import type { IconNode } from '@ember-joinery/ember/components/icon'

/** The strings a `<FileUpload>` shows, each an argument with an English default. */
export interface FileUploadLabels {
  /** The drop zone's call to action. */
  prompt: string
  /** What follows it where the browser can drag and drop. */
  hint: string
  /** What the zone says while files are dragged over it. */
  dropLabel: string
  /** A line under the hint, such as which files it takes. */
  description: string | undefined
  /** Names the files a choice or drop turned away, as `@accept` doesn't take them. */
  rejectedLabel: (names: string[]) => string
  /** Names the files a drop of several left out, without `@multiple`. */
  leftOutLabel: (names: string[]) => string
  /** Names a file's remove button. */
  removeLabel: (name: string) => string
  /** Names a failed upload's retry button. */
  retryLabel: (name: string) => string
  /** Names a file's progress bar while it uploads. */
  progressLabel: (name: string) => string
}

const extensionIcons = (icon: IconNode, ...extensions: string[]): [string, IconNode][] =>
  extensions.map(extension => [extension, icon])

/** The icon of each extension that says what a file is. */
const ICONS = new Map<string, IconNode>([
  ...extensionIcons(FileText, 'pdf', 'txt', 'md', 'doc', 'docx', 'odt', 'rtf', 'pages'),
  ...extensionIcons(FileSpreadsheet, 'csv', 'tsv', 'xls', 'xlsx', 'ods', 'numbers'),
  ...extensionIcons(FileArchive, 'zip', 'gz', 'tgz', 'tar', 'rar', '7z', 'bz2', 'xz'),
  ...extensionIcons(FileAudio, 'mp3', 'wav', 'ogg', 'flac', 'm4a', 'aac'),
  ...extensionIcons(FileVideo, 'mp4', 'mov', 'webm', 'mkv', 'avi', 'm4v'),
  ...extensionIcons(FileImage, 'png', 'jpg', 'jpeg', 'gif', 'webp', 'avif', 'svg', 'heic'),
  ...extensionIcons(FileImage, 'bmp', 'tiff'),
])

/** The icon of an image, a video or audio, from the MIME type. */
function mediaIcon(type: string): IconNode | undefined {
  if (type.startsWith('image/')) return FileImage
  if (type.startsWith('video/')) return FileVideo
  if (type.startsWith('audio/')) return FileAudio
  return undefined
}

const isText = (type: string): boolean => type.startsWith('text/') || type === 'application/pdf'

/** The lucide icon for a file: from the type of an image, a video or audio, else its extension. */
export function fileIcon(name: string, type = ''): IconNode {
  const extension = name.includes('.') ? name.split('.').pop()!.toLowerCase() : ''
  const icon = mediaIcon(type) ?? ICONS.get(extension)
  // The type of a CSV file says more than the extension of a text.
  if (type === 'text/csv' && (!icon || icon === FileText)) return FileSpreadsheet
  return icon ?? (isText(type) ? FileText : FileIcon)
}
