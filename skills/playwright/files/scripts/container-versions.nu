export def main []: nothing -> record {
    let manifest = (open package.json)
    {
        NODE_VERSION: $manifest.engines.node
        PNPM_VERSION: $manifest.engines.pnpm
        PLAYWRIGHT_VERSION: ($manifest.devDependencies | get "@playwright/test")
    }
}
