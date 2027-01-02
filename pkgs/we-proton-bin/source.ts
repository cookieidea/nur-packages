import { github } from "nix-repin";

// 上游发布的是完整 GE-Proton 改版 tar.xz；用 release 资产模式，
// 版本号和哈希直接从 GitHub release（tag/asset digest）生成。
export default github.release({
  repository: "SHORiN-KiWATA/we-proton",
  stripPrefix: "we-proton-",
  tagPattern: "we-proton-ge[0-9]+-[0-9]+-[0-9]+",
  assets: {
    "x86_64-linux": "we-proton-{version}.tar.xz",
  },
});
