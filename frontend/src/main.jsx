/**
 * @screen
 * 화면 : 공통 — React 진입점 (엔트리)
 * 파일 : frontend/src/main.jsx
 */

import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App.jsx';
import './index.css';

ReactDOM.createRoot(document.getElementById('root')).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
