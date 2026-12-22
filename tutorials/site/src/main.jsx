import 'bootstrap/dist/css/bootstrap.min.css';
import './style.css';
import { createRoot } from 'react-dom/client';
import { App } from './App.jsx';

const dark = window.matchMedia('(prefers-color-scheme: dark)');
const applyTheme = () => { document.documentElement.dataset.bsTheme = dark.matches ? 'dark' : 'light'; };
dark.addEventListener('change', applyTheme);
applyTheme();

createRoot(document.getElementById('root')).render(<App />);
