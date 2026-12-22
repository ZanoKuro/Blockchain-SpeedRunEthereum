import type { NextConfig } from "next";


const nextConfig: NextConfig = {
  reactStrictMode: true,
  experimental: { cpus: 2 },
  devIndicators: false,
  typescript: {
    ignoreBuildErrors: false
  }
};

const isIpfs = process.env.NEXT_PUBLIC_IPFS_BUILD === "true";

if (isIpfs) {
  nextConfig.output = "export";
  nextConfig.trailingSlash = true;
  nextConfig.images = {
    unoptimized: true,
  };
}



module.exports = nextConfig;