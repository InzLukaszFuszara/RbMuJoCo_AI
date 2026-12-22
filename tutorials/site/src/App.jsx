import { useEffect, useState } from 'react';
import { Home } from './Home.jsx';
import { Sidebar } from './Sidebar.jsx';
import { useStored } from './storage.js';
import { TEXTS } from './texts.js';
import { Tutorial } from './Tutorial.jsx';
import { TUTORIALS } from './tutorials.js';

// Addresses look like #/pl/basic-01-installation.
function useAddress() {
  const [hash, setHash] = useState(window.location.hash);
  useEffect(() => {
    const update = () => setHash(window.location.hash);
    window.addEventListener('hashchange', update);
    return () => window.removeEventListener('hashchange', update);
  }, []);
  const [, language, id] = hash.split('/');
  return { language, id };
}

export function App() {
  const address = useAddress();
  const [saved, setSaved] = useStored('language', navigator.language?.startsWith('pl') ? 'pl' : 'en');
  const [done, setDone] = useStored('done', []);
  const language = TEXTS[address.language] ? address.language : saved;
  const texts = TEXTS[language];
  const tutorial = TUTORIALS.find(({ id }) => id === address.id);

  useEffect(() => {
    document.documentElement.lang = language;
    document.title = tutorial ? `${tutorial.title[language]} – ${texts.brand}` : texts.brand;
    if (language !== saved) setSaved(language);
  }, [language, tutorial]);
  useEffect(() => { window.scrollTo(0, 0); }, [address.id]);

  const toggleDone = (id) => setDone(done.includes(id) ? done.filter((other) => other !== id) : [...done, id]);
  const shared = { language, texts, done };

  return (
    <>
      <header className="navbar border-bottom sticky-top bg-body">
        <div className="container-xl">
          <a className="navbar-brand fw-bold" href={`#/${language}`}>{texts.brand}</a>
          <nav className="btn-group btn-group-sm" aria-label={texts.language}>
            {Object.keys(TEXTS).map((code) => (
              <a key={code} href={`#/${code}${address.id ? `/${address.id}` : ''}`} lang={code} hrefLang={code}
                className={`btn btn-outline-primary ${code === language ? 'active' : ''}`}
                aria-current={code === language}>{code.toUpperCase()}</a>
            ))}
          </nav>
        </div>
      </header>
      {address.id ? (
        <div className="container-xl layout">
          <Sidebar {...shared} current={address.id} />
          <main className="py-4">
            {tutorial
              ? <Tutorial key={tutorial.id} {...shared} tutorial={tutorial} onToggle={() => toggleDone(tutorial.id)} />
              : <p className="alert alert-warning">{texts.missing} <a href={`#/${language}`}>{texts.home}</a></p>}
          </main>
        </div>
      ) : <Home {...shared} />}
    </>
  );
}
