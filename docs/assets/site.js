(() => {
  'use strict';

  const root = document.documentElement;
  const LANG_KEY = 'site-lang';
  const THEME_KEY = 'site-theme';
  const SUPPORTED = ['zh-Hans', 'zh-Hant', 'en', 'ja', 'es'];

  const storage = {
    get(key) {
      try {
        return localStorage.getItem(key);
      } catch (e) {
        return null;
      }
    },
    set(key, value) {
      try {
        localStorage.setItem(key, value);
      } catch (e) {
        /* 忽略隐私模式等场景下的存储失败 */
      }
    },
  };

  const normalize = (text) => String(text || '').replace(/\s+/g, ' ').trim();

  const dictFor = (lang) =>
    (window.SITE_I18N && window.SITE_I18N[lang]) || null;

  const translate = (lang, key) => {
    const dict = dictFor(lang);
    return dict && Object.prototype.hasOwnProperty.call(dict, key)
      ? dict[key]
      : null;
  };

  /* ---------------------------------------------------------------- i18n */
  const TEXT_SELECTORS = [
    'header.site .wrap > strong',
    'header.site nav a',
    '.badges .badge',
    '.hero h1',
    '.hero p.lead',
    '.actions .btn',
    '.hero-tabs button',
    '.hotspot span',
    '.highlights .card h3',
    '.highlights .card p',
    'section h2',
    'section p.sub',
    '#tools .tool h3',
    '#tools .tool p',
    '.gallery figcaption',
    '.downloads .platform',
    '.downloads strong',
    '.downloads p',
    '.downloads .file',
    '.download-note',
    '#dev table th',
    '#dev table td',
    'footer.site .wrap > span',
    'footer.site nav a',
  ];

  const textRecords = [];
  const textSeen = new Set();
  TEXT_SELECTORS.forEach((selector) => {
    document.querySelectorAll(selector).forEach((el) => {
      if (textSeen.has(el)) return;
      const key = normalize(el.innerHTML);
      if (!key) return;
      textSeen.add(el);
      textRecords.push({ el, key, original: key });
    });
  });

  const attrRecords = [];
  const attrSeen = new WeakMap();
  const addAttrRecord = (el, attr) => {
    const seen = attrSeen.get(el) || new Set();
    if (seen.has(attr)) return;
    const key = normalize(el.getAttribute(attr));
    if (!key) return;
    seen.add(attr);
    attrSeen.set(el, seen);
    attrRecords.push({ el, attr, key, original: key });
  };
  document.querySelectorAll('img[alt]').forEach((el) => {
    addAttrRecord(el, 'alt');
  });
  document.querySelectorAll('.hero-shot').forEach((el) => {
    addAttrRecord(el, 'aria-label');
  });
  document.querySelectorAll('.hero-tabs').forEach((el) => {
    addAttrRecord(el, 'aria-label');
  });
  document.querySelectorAll('.hotspot').forEach((el) => {
    addAttrRecord(el, 'aria-label');
    addAttrRecord(el, 'title');
  });

  const originalTitle = document.title;
  const metaDescription = document.querySelector('meta[name="description"]');
  const originalDescription = metaDescription
    ? metaDescription.getAttribute('content') || ''
    : '';

  let currentLang = 'zh-Hans';
  let currentTheme = root.getAttribute('data-theme') === 'light' ? 'light' : 'dark';
  let currentSlide = 'tools';

  const UPDATE_LABELS = () => {
    const toggle = document.getElementById('theme-toggle');
    if (toggle) {
      const key = currentTheme === 'light' ? '@theme.toDark' : '@theme.toLight';
      const fallback =
        currentTheme === 'light' ? '切换到深色模式' : '切换到浅色模式';
      const label = translate(currentLang, key) || fallback;
      toggle.setAttribute('aria-label', label);
      toggle.setAttribute('title', label);
    }
    const select = document.getElementById('lang-select');
    if (select) {
      const label = translate(currentLang, '@lang.label') || '切换语言';
      select.setAttribute('aria-label', label);
      select.setAttribute('title', label);
    }
  };

  const HERO_CAPTION_FALLBACK = {
    commands: '命令速查：34 部手册，4589 条命令，支持全局搜索与一键复制',
    tools: '工具页：按分类展示，支持分类下拉筛选与搜索、置顶，点开即用',
    settings: '设置：外观、语言、工具默认值与命令数据；深 / 浅色截图随网站主题切换',
  };

  const updateHeroCaption = () => {
    const caption = document.querySelector('#hero-caption');
    if (!caption || !currentSlide) return;
    caption.textContent =
      translate(currentLang, `@hero.caption.${currentSlide}`) ||
      HERO_CAPTION_FALLBACK[currentSlide] ||
      '';
  };

  const applyLanguage = (lang, persist) => {
    if (!SUPPORTED.includes(lang)) lang = 'zh-Hans';
    currentLang = lang;
    root.setAttribute('lang', lang);
    root.setAttribute('data-site-lang', lang);
    if (persist) storage.set(LANG_KEY, lang);

    textRecords.forEach(({ el, key, original }) => {
      const value = translate(lang, key);
      el.innerHTML = value === null ? original : value;
    });
    attrRecords.forEach(({ el, attr, key, original }) => {
      const value = translate(lang, key);
      el.setAttribute(attr, value === null ? original : value);
    });

    document.title = translate(lang, '@title') || originalTitle;
    if (metaDescription) {
      metaDescription.setAttribute(
        'content',
        translate(lang, '@description') || originalDescription,
      );
    }

    const select = document.getElementById('lang-select');
    if (select) select.value = lang;

    UPDATE_LABELS();
    updateHeroCaption();
  };

  /* ---------------------------------------------------------------- 主题 */
  const applyThemeSources = (theme) => {
    const light = theme === 'light';
    document.querySelectorAll('picture source[media]').forEach((source) => {
      source.media = light ? 'all' : 'not all';
    });
  };

  const applyTheme = (theme, persist) => {
    currentTheme = theme === 'light' ? 'light' : 'dark';
    root.setAttribute('data-theme', currentTheme);
    applyThemeSources(currentTheme);
    UPDATE_LABELS();
    if (persist) storage.set(THEME_KEY, currentTheme);
  };

  /* ---------------------------------------------------------------- Hero 切换 */
  const initHero = () => {
    const hero = document.querySelector('.hero-shot');
    if (!hero) return;
    const slides = Array.from(hero.querySelectorAll('.hero-slide'));
    const tabs = Array.from(hero.querySelectorAll('.hero-tabs button'));
    const hotspots = Array.from(hero.querySelectorAll('.hotspot'));
    const controls = tabs.concat(hotspots);

    const select = (name) => {
      if (!name) return;
      currentSlide = name;
      slides.forEach((slide) => {
        slide.hidden = slide.dataset.slide !== name;
      });
      tabs.forEach((btn) => {
        const on = btn.dataset.slide === name;
        btn.classList.toggle('active', on);
        btn.setAttribute('aria-selected', on ? 'true' : 'false');
      });
      hotspots.forEach((btn) => {
        const on = btn.dataset.slide === name;
        btn.setAttribute('aria-pressed', on ? 'true' : 'false');
      });
      updateHeroCaption();
    };

    controls.forEach((btn) => {
      btn.addEventListener('click', () => select(btn.dataset.slide));
    });
    select(currentSlide);
  };

  /* ---------------------------------------------------------------- 绑定控件 */
  const bindControls = () => {
    const toggle = document.getElementById('theme-toggle');
    if (toggle) {
      toggle.addEventListener('click', () => {
        applyTheme(currentTheme === 'light' ? 'dark' : 'light', true);
      });
    }
    const select = document.getElementById('lang-select');
    if (select) {
      select.addEventListener('change', () => {
        applyLanguage(select.value, true);
      });
    }
    if (window.matchMedia) {
      const media = window.matchMedia('(prefers-color-scheme: light)');
      const onSystemChange = (event) => {
        const saved = storage.get(THEME_KEY);
        if (saved !== 'light' && saved !== 'dark') {
          applyTheme(event.matches ? 'light' : 'dark', false);
        }
      };
      if (media.addEventListener) {
        media.addEventListener('change', onSystemChange);
      } else if (media.addListener) {
        media.addListener(onSystemChange);
      }
    }
  };

  const initialLang = SUPPORTED.includes(root.getAttribute('lang'))
    ? root.getAttribute('lang')
    : 'zh-Hans';
  initHero();
  bindControls();
  applyTheme(currentTheme, false);
  applyLanguage(initialLang, false);
})();
