# 📱 Quillio – Flutter App Specification (Cursor-Optimized)

## 🧩 Project Overview

**App Name:** Quillio
**Platform:** Flutter (iOS & Android)
**App Type:** Blog / Wiki / Social Post Manager (Offline-first)

### ✨ Description

Quillio is a clean and modern mobile application that allows users to create, manage, and share text-based posts with multiple images. It works fully offline using local storage and is designed mainly for demonstration/assignment purposes.

The app focuses on simplicity, speed, and a beautiful UI/UX experience.

---

## 🎯 Core Features

### 📝 Post Creation & Editing

* Create a new post with:

  * Title (optional)
  * **Rich text editor** (bold, italic, underline, lists, headings)
  * Multiple image attachments
  * Tags and category selection
* Edit existing posts

---

### 📂 Post Management (Local Storage)

* View list of posts
* View single post (detail screen)
* Update post
* Delete:

  * Single post
  * Multiple selected posts
* Search posts by:

  * Title
  * Content text
  * Tags
  * Category

---

### 🗄️ Local Database

* Use **SQLite** for offline storage
* Suggested structure:

```sql
posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT,
  content TEXT,
  category_id INTEGER,
  created_at DATETIME,
  updated_at DATETIME
);

categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT
);

tags (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT
);

post_tags (
  post_id INTEGER,
  tag_id INTEGER
);

images (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  post_id INTEGER,
  image_path TEXT
);
```

---

### 🖼️ Image Support

* Attach **multiple images** from:

  * 📷 Camera
  * 🖼️ Gallery
* Store images locally (path reference in DB)

---

### 📝 Rich Text Editor

* Support:

  * Bold / Italic / Underline
  * Bullet & numbered lists
  * Headings
* Store content as HTML or Delta JSON
* Recommended package: `flutter_quill`

---

### 🏷️ Tags & Categories

* Assign one category per post
* Assign multiple tags per post
* Filter/search by tag or category

---

### 📤 Sharing

* Share a single post (text + images) via native share dialog

---

### 🌗 Theme Support

* Light Mode
* Dark Mode

---

## 🎨 UI Theme (Clean & Modern)

### ☀️ Light Mode

* Primary: `#4F46E5`
* Secondary: `#06B6D4`
* Background: `#F9FAFB`
* Surface: `#FFFFFF`
* Text: `#111827`

### 🌙 Dark Mode

* Primary: `#6366F1`
* Secondary: `#22D3EE`
* Background: `#030712`
* Surface: `#111827`
* Text: `#F9FAFB`

---

## 🔄 User Flow

1. Open App → View post list
2. Add post → Enter text → Attach images → Save
3. View post details
4. Edit or delete post
5. Search/filter posts
6. Select multiple → Delete
7. Share post

---

## 🧱 Architecture (Cursor-Friendly)

```
lib/
 ├── core/
 │    ├── theme/
 │    ├── utils/
 │
 ├── data/
 │    ├── models/
 │    ├── database/
 │    ├── repositories/
 │
 ├── features/
 │    ├── posts/
 │    │     ├── screens/
 │    │     ├── widgets/
 │    │     ├── controllers/
 │
 ├── main.dart
```

---

## 📦 Key Packages

* `sqflite`
* `path_provider`
* `image_picker`
* `share_plus`
* `flutter_riverpod`
* `flutter_quill`

---

## ⚙️ Functional Checklist

* [ ] Rich text editor
* [ ] Tags & categories
* [ ] Multiple image attachments
* [ ] CRUD posts
* [ ] Search & filter
* [ ] SQLite storage
* [ ] Share functionality
* [ ] Light/Dark mode

---

## 🚀 Notes for Cursor

* Keep files modular
* Separate UI and logic
* Use repository pattern
* Avoid overly large files

---

## ✅ Final Scope Decision

* Rich Text Editor ✅
* Tags & Categories ✅
* Offline Only ✅
* Multiple Images per Post ✅
