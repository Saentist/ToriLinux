#!/bin/bash
set -euo pipefail

echo "==> Checking patch dependencies"

command -v patch >/dev/null 2>&1 || {
    echo "ERROR: patch is not installed"
    exit 1
}

command -v rdfind >/dev/null 2>&1 || {
    echo "ERROR: rdfind is not installed"
    exit 1
}

echo "==> Checking mkarchiso"

if [[ ! -f /usr/bin/mkarchiso ]]; then
    echo "ERROR: /usr/bin/mkarchiso not found"
    exit 1
fi

echo "==> Applying mkarchiso patch"

PATCH_FILE="$(mktemp)"
trap 'rm -f "$PATCH_FILE"' EXIT

cat > "$PATCH_FILE" <<'EOF'
--- /usr/bin/mkarchiso
+++ /usr/bin/mkarchiso
@@ -1212,6 +1212,10 @@

 # Build airootfs filesystem image
 _prepare_airootfs_image() {
+    _msg_info 'Deduping files in the pacstrap directory...'
+    rdfind -checksum sha256 -makehardlinks true -makeresultsfile false "${pacstrap_dir:?}/"
+    _msg_info 'Done!'
+
     _run_once "_mkairootfs_${airootfs_image_type}"
     _mkchecksum

@@ -1227,6 +1231,15 @@
     if [[ -v cert_list ]]; then
         _cms_sign_artifact "${airootfs_image_filename}"
     fi
+
+    if [[ -z "${pacstrap_dir:-}" || "${pacstrap_dir}" == "/" ]]; then
+        echo "ERROR: Unsafe pacstrap_dir: ${pacstrap_dir:-UNSET}" >&2
+        exit 1
+    fi
+
+    _msg_info 'Removing the pacstrap directory...'
+    rm -rf -- "${pacstrap_dir:?}"
+    _msg_info 'Done!'
 }

 # export build artifacts for netboot
EOF

echo "==> Testing patch compatibility"

patch --dry-run --batch -d / -p0 < "$PATCH_FILE"

echo "==> Applying patch"

patch --batch -d / -p0 < "$PATCH_FILE"

echo "==> Verifying rdfind"

rdfind -version

echo "==> mkarchiso modification completed"
