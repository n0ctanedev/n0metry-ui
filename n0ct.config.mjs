// @ts-check

/**
 * N0metry documentation site configuration.
 * @satisfies {import('@n0ctanedev/starlight-n0ct').N0ctConfig}
 */
const config = {
  title: "N0metry — Desktop Design Ecosystem",
  favicon: "/favicons/n0metry.svg",
  description: "The architecture and framework-independent design laws of N0metry.",
  sidebar: {
    topicDisplay: "list",
    topics: [
      {
        label: "Foundations",
        id: "foundations",
        icon: "lucide:layers",
        link: "/foundations/",
        directory: "foundations"
      },
      {
        label: "Design Laws",
        id: "design-laws",
        icon: "lucide:compass",
        link: "/design-laws/",
        directory: "design-laws"
      },
      {
        label: "Guides",
        id: "guides",
        icon: "lucide:book-open",
        link: "/guides/",
        directory: "guides"
      },
      {
        label: "Reference",
        id: "reference",
        icon: "lucide:library",
        link: "/reference/",
        directory: "reference"
      }
    ]
  },
  integrations: {
    basePath: {},
    announcement: {},
    kbd: false,
    llmsTxt: {},
    scrollToTop: {},
    llmActions: {},
    sidebarSwipe: {},
    linksValidator: false,
    tags: {},
    imageZoom: {},
    quiz: false,
    codeblocks: {},
    katex: {},
    mermaid: {},
    pwa: false
  },
  versioning: {
    versions: [
      {
        slug: "0.0",
        label: "v0.0"
      }
    ],
    current: {
      label: "Latest"
    }
  },
  footer: {
    text: "N0metry · Governed by N0ctaneTeam",
    links: [
      {
        label: "N0metry repository",
        link: "https://github.com/n0ctanedev/n0metry-ui",
        newTab: true
      },
      {
        label: "N0ctaneTeam",
        link: "https://github.com/n0ctanedev",
        newTab: true
      }
    ],
    icons: [
      {
        icon: "lucide:github",
        link: "https://github.com/n0ctanedev/n0metry-ui",
        label: "GitHub",
        newTab: true
      }
    ]
  },
  starlight: {
    logo: {
      dark: "/logos/n0metry-monitor.svg",
      light: "/logos/n0metry-monitor.svg",
      alt: "N0metry documentation"
    }
  },
  icons: {
    iconDir: "./src/icons",
    include: {
      lucide: ["*"]
    }
  },
  theme: {
    defaultTheme: "n0metry",
    themes: {
      n0metry: {
        label: "N0metry",
        favicon: "/favicons/n0metry.svg",
        logo: {
          dark: "/logos/n0metry-monitor.svg",
          light: "/logos/n0metry-monitor.svg"
        },
        colors: {
          dark: {
            palette: {
              primary: "#F25CFF",
              secondary: "#8C42FF",
              accent: "#00E5FF",
              surface: "#131626",
              text: "#E6EAF8",
              highlight: "#2A85FF",
              highlightText: "#080A15",
              background: "#0B0D17"
            }
          },
          light: {
            palette: {
              primary: "#B72DBF",
              secondary: "#7540CE",
              accent: "#00AFC2",
              surface: "#FFFFFF",
              text: "#211D32",
              highlight: "#286DCE",
              highlightText: "#FFFFFF",
              background: "#F6F5FB"
            }
          }
        }
      },
      dracula: {
        label: "Dracula",
        favicon: "/favicons/n0metry.svg",
        logo: {
          dark: "/logos/n0metry-monitor.svg",
          light: "/logos/n0metry-monitor.svg"
        },
        colors: {
          dark: {
            palette: {
              primary: "#BD93F9",
              secondary: "#FF79C6",
              accent: "#8BE9FD",
              surface: "#343746",
              text: "#F8F8F2",
              highlight: "#44475A",
              highlightText: "#F8F8F2",
              background: "#282A36"
            }
          },
          light: {
            palette: {
              primary: "#644AC9",
              secondary: "#A3144D",
              accent: "#036A96",
              surface: "#ECE9DF",
              text: "#1F1F1F",
              highlight: "#CFCFDE",
              highlightText: "#1F1F1F",
              background: "#FFFBEB"
            }
          }
        }
      }
    },
    glow: "balanced",
    contentWidth: "55rem",
    sidebarWidth: "17rem"
  }
};

export default config;
