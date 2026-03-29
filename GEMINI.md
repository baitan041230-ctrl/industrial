# GEMINI.md - Chaoyang District Industrial Chain Insight Platform (朝阳区产业链洞察平台)

## Project Overview

This project is a comprehensive industrial chain analysis platform designed for the Chaoyang District. it provides tools for visualizing industrial structures, profiling industries and enterprises, and leveraging AI for decision support. It features an interactive "Panoramic Industrial Chain Tree" (全景产业链树谱) and an AI-powered chat assistant.

### Key Technologies

- **Frontend:** React 19, Vite 7, TypeScript, Ant Design (v6), ECharts, Ant Design Charts/Plots.
- **Backend:** Node.js, Express (v5), MySQL (`mysql2/promise`).
- **AI Integration:** 暂时使用 DeepSeek API 作为智能诊断模块的 DEMO 示例，落地时将使用团队自己微调的模型替代.
- **State Management:** React Hooks, React Router DOM (v7).

## Project Structure

- `project/`: 平台的前后端代码.
  - `server.js`: Unified Express backend handling API requests, database interactions, and AI chat integration.
  - `src/`: Main frontend source directory.
    - `layouts/MainLayout.tsx`: Primary application layout with navigation.
    - `pages/`: Page-level components organized by feature (Home, IndustryPortrait, IndustryScore, SystemMgmt, etc.).
    - `components/`: Reusable UI components for dashboards and lists.
  - `vite.config.ts`: Vite configuration with backend proxy (`/api` -> `http://localhost:3001`).
- `data/`: 平台将要内置的数据，以及配套的 sql 代码.
  - `example/`: 部分数据的原型和示例.
  - `sql/`: 在 MySQL 中运行的 sql 代码，便于平台在多个设备上复现.

## Getting Started

### Prerequisites

- Node.js installed.
- MySQL database named `industrial_chain` running locally.
- Execute `data/sql/init.sql` to initialize the database schema and sample data.

### Building and Running

```bash
cd project
```

1. **Install Dependencies:**
   ```bash
   npm install
   ```
2. **Start Backend Server:**
   ```bash
   node server.js
   ```
   _Note: Ensure MySQL credentials in `server.js` match your local setup._
3. **Start Frontend (Vite):**
   ```bash
   npm run dev
   ```
4. **Build for Production:**
   ```bash
   npm run build
   ```

## Development Conventions

- **Naming:** Follow PascalCase for React components and camelCase for functions/variables.
- **Styling:** Use Ant Design components. Custom styles should be kept in separate `.css` files or as cleanly managed inline styles for specific layout adjustments.
- **Type Safety:** Maintain strict TypeScript typing. Update `project/src/types.d.ts` as needed.
- **API Requests:** Frontend requests to `/api/*` are automatically proxied to the backend at port 3001.
- **Routing:** Use `react-router-dom` defined in `project/src/App.tsx`.

## Core Features

- **Advanced Search (高级搜索):** Multi-dimensional filtering for enterprises.
- **Industry Portrait (行业画像):** Detailed scoring and visualization of specific industry segments.
- **Enterprise Profile (企业画像):** Comprehensive data view for individual companies.
- **Smart Diagnosis (智能诊断):** AI-driven chat interface for exploring industrial data.
- **Tag Library Management (标签体系库):** Systematic management of industry and enterprise tags.

## TODO / Roadmap


  - `data/example/数据原型 V1.xml` 中的 **行业分类**，是产业链树谱新的多级标签.
  - `data/example/数据原型 V1.xml` 中的设计既用于企业多维数据，也用于企业多维标签 (用于高级搜索、画像、系统管理等功能).

- User 已经多次使用 `data/sql/init.sql` 在 MySQL 中反复删建库，并与前后端打通
  - 如果要修改 `data/sql/init.sql`，请保持已有的代码不变，并在此基础上修改 (不要无法实际运行的简洁版，只要完整版)
- 如果没有明确说**优化前端**，则保持平台前端设计不变.
- **便于协作与复现**: 便于团队其他成员用最少的时间成本从 Github 复现和开发.
- 将原来的数据库全部清除，按照`data\example\区域产业链洞察平台数据库设计_数据表_表格.csv`在数据库中重新建库
- `data\example\前4800家企业数据汇总.xlsx`是最新的数据，已经按照`data\example\区域产业链洞察平台数据库设计_数据表_表格.csv`中设计的数据样式导入新建的数据库
- `data\example\100家打标结果.xlsx`是包含行业维度标签的100家企业，同样已经导入到数据库中
- 目前只针对`project\src\pages\IndustryClass`产业分类、`project\src\pages\AdvancedSearch`高级搜索、`project\src\pages\IndustryPortrait\IndustryProfile.tsx`行业画像，这三个页面和其所关联的后端数据接口、数据库进行优化
- `data\example\4800家企业打标结果.xlsx`是最新的包含行业维度的4800家企业，将其导入到数据库中，替换掉原先的包含行业维度标签的100家企业


