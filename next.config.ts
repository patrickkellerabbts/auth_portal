import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Erzeugt .next/standalone für ein kleines Docker-Image
  output: "standalone",
};

export default nextConfig;
