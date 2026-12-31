/** @type {import('next').NextConfig} */
const isGitHubPages = process.env.GITHUB_PAGES === "true";

const nextConfig = {
  reactStrictMode: true,
  ...(isGitHubPages && {
    output: "export",
    basePath: "/ronak27",
    assetPrefix: "/ronak27/",
    trailingSlash: true,
  }),
};

export default nextConfig;
