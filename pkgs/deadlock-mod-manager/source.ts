import { github } from "nix-repin";

export default github.release({
  repository: "deadlock-mod-manager/deadlock-mod-manager",
  stripPrefix: "v",
  assets: {
    "x86_64-linux": "Deadlock\\.Mod\\.Manager_{version}_amd64\\.deb",
  },
});
