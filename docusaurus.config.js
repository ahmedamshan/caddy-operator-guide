// @ts-check
import {themes as prismThemes} from 'prism-react-renderer';

const owner = 'ahmedamshan';
const repo = 'caddy-operator-guide';
const repoUrl = `https://github.com/${owner}/${repo}`;

/** @type {import('@docusaurus/types').Config} */
const config = {
  title: 'Caddy operator guide',
  tagline: 'Deploy, operate, and troubleshoot the Caddy web server on Linux',
  favicon: 'img/favicon.svg',

  url: `https://${owner}.github.io`,
  baseUrl: `/${repo}/`,
  organizationName: owner,
  projectName: repo,
  trailingSlash: false,

  // Fail the build when a link or heading anchor is broken.
  onBrokenLinks: 'throw',
  onBrokenAnchors: 'throw',

  future: {v4: true},
  // Allow short heading IDs, such as {#start}, and HTML comments, which turn Vale off and on.
  markdown: {mdx1Compat: {headingIds: true, comments: true}},
  i18n: {defaultLocale: 'en', locales: ['en']},

  presets: [
    [
      'classic',
      /** @type {import('@docusaurus/preset-classic').Options} */
      ({
        docs: {
          routeBasePath: '/',
          sidebarPath: './sidebars.js',
          editUrl: `${repoUrl}/edit/main/`,
        },
        blog: false,
        theme: {customCss: './src/css/custom.css'},
      }),
    ],
  ],

  themeConfig:
    /** @type {import('@docusaurus/preset-classic').ThemeConfig} */
    ({
      colorMode: {respectPrefersColorScheme: true},
      navbar: {
        title: 'Caddy operator guide',
        items: [
          {to: '/deploy', label: 'Deploy', position: 'left'},
          {to: '/commands', label: 'Commands', position: 'left'},
          {to: '/troubleshooting', label: 'Troubleshooting', position: 'left'},
          {to: '/release-notes', label: 'Release notes', position: 'left'},
          {href: repoUrl, label: 'GitHub', position: 'right'},
        ],
      },
      footer: {
        style: 'light',
        copyright:
          'Documentation sample by Ahmed Amshan. Not affiliated with the Caddy project.',
      },
      prism: {
        theme: prismThemes.github,
        darkTheme: prismThemes.dracula,
        additionalLanguages: ['bash', 'json'],
      },
    }),
};

export default config;
