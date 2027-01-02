import { github } from "nix-repin";

export default github.release({
  repository: "LumeCraft-Labs/K7sfunc",
  assets: {
    "x86_64-linux": "k7sfunc-{version}.tar.gz",
  },
});
