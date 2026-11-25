/* 统计 src/content/posts 下所有文章的 tag 使用情况 */

import fs from "node:fs"
import path from "node:path"

const ROOT = "./src/content/posts"

function walk(dir) {
  const files = []
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name)
    if (entry.isDirectory()) files.push(...walk(full))
    else if (/\.mdx?$/i.test(entry.name)) files.push(full)
  }
  return files
}

function unquote(s) {
  const t = s.trim()
  if (t.length >= 2 && (t[0] === '"' || t[0] === "'") && t.at(-1) === t[0]) {
    return t.slice(1, -1).trim()
  }
  return t
}

function parseTags(frontmatter) {
  const lines = frontmatter.split(/\r?\n/)
  const i = lines.findIndex((l) => /^tags\s*:/.test(l))
  if (i === -1) return []

  const value = lines[i].replace(/^tags\s*:/, "").trim()
  let rawTags = []

  if (value.startsWith("[")) {
    // 行内数组：tags: [A, B, C]（支持跨行直到 ]）
    let buf = value
    let j = i
    while (!buf.includes("]") && j + 1 < lines.length) {
      j++
      buf += ` ${lines[j].trim()}`
    }
    const inner = buf.slice(buf.indexOf("[") + 1, buf.lastIndexOf("]"))
    rawTags = inner.split(",")
  } else if (value === "") {
    // 块状列表：
    // tags:
    //   - A
    //   - B
    for (let j = i + 1; j < lines.length; j++) {
      const m = lines[j].match(/^\s+-\s+(.*)$/)
      if (!m) break
      rawTags.push(m[1])
    }
  } else {
    rawTags = [value]
  }

  return [...new Set(rawTags.map(unquote).filter(Boolean))]
}

function charWidth(ch) {
  const cp = ch.codePointAt(0)
  const wide =
    (cp >= 0x1100 && cp <= 0x115f) ||
    (cp >= 0x2e80 && cp <= 0xa4cf) ||
    (cp >= 0xac00 && cp <= 0xd7a3) ||
    (cp >= 0xf900 && cp <= 0xfaff) ||
    (cp >= 0xfe30 && cp <= 0xfe4f) ||
    (cp >= 0xff00 && cp <= 0xff60) ||
    (cp >= 0xffe0 && cp <= 0xffe6) ||
    (cp >= 0x1f300 && cp <= 0x1faff)
  return wide ? 2 : 1
}

function padEndW(s, width) {
  const w = [...s].reduce((acc, ch) => acc + charWidth(ch), 0)
  return s + " ".repeat(Math.max(0, width - w))
}

const files = walk(ROOT).sort()
const counts = new Map()
const tagless = []
let taggedPosts = 0

for (const file of files) {
  const text = fs.readFileSync(file, "utf8").replace(/^﻿/, "")
  const match = text.match(/^---\r?\n([\s\S]*?)\r?\n---/)
  const tags = match ? parseTags(match[1]) : []

  if (tags.length === 0) {
    tagless.push(file)
    continue
  }
  taggedPosts++
  for (const tag of tags) counts.set(tag, (counts.get(tag) || 0) + 1)
}

const sorted = [...counts.entries()].sort(
  (a, b) => b[1] - a[1] || a[0].localeCompare(b[0], "zh")
)
const singletons = sorted.filter(([, n]) => n === 1)
const postsWithTagsCounts = files.length - tagless.length
const avg = postsWithTagsCounts
  ? (sorted.reduce((acc, [, n]) => acc + n, 0) / postsWithTagsCounts).toFixed(2)
  : "0"

const countW = Math.max(4, ...sorted.map(([, n]) => String(n).length))
const tagW = Math.max(2, ...sorted.map(([t]) => [...t].reduce((a, c) => a + charWidth(c), 0)))

console.log(`扫描 ${ROOT}：${files.length} 篇文章\n`)
console.log(`唯一 tag 数：${counts.size}`)
console.log(`含 tag 文章：${taggedPosts}（无 tag：${tagless.length}）`)
console.log(`有 tag 文章人均 tag 数：${avg}\n`)

console.log(`${padEndW("次数", countW)}  tag`)
console.log(`${"-".repeat(countW)}  ${"-".repeat(tagW)}`)
for (const [tag, n] of sorted) {
  console.log(`${padEndW(String(n), countW)}  ${tag}`)
}

if (singletons.length > 0) {
  console.log(`\n只使用一次的 tag（${singletons.length} 个）：`)
  console.log(singletons.map(([t]) => t).join("、"))
}

if (tagless.length > 0) {
  console.log(`\n无 tag 的文章：`)
  for (const file of tagless) console.log(`  ${file}`)
}
