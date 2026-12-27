import { createRoot } from "react-dom/client";
import { App } from "./app";

const root = document.querySelector("#app");
if (root === null) {
    throw new Error("index.html has no #app element");
}
createRoot(root).render(<App />);
