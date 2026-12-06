use lib/log.nu

# Rename a SOPS key across the environment files.
def main [
    old_key: string # Key to rename
    new_key: string # New key name
]: nothing -> nothing {
    let old = ([$old_key] | to json --raw)
    let new = ([$new_key] | to json --raw)
    for file in (glob '.env.*.yaml') {
        log info $"($file | path basename): ($old_key) -> ($new_key)"
        let value = (^sops decrypt --extract $old $file)
        $value | str trim | to json --raw | ^sops set --value-stdin $file $new
        ^sops unset $file $old
    }
}
