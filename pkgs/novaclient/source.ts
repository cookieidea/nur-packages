import { github } from "nix-repin";

export default github.release({
  repository: "theosalessou/NovaClient-Dist",
  assets: {
    "x86_64-linux": "NovaClient-{version}-linux-x86_64\\.zip",
  },
});
