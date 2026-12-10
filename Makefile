# © 2026 Esa Salahuddin. All rights reserved. See LICENSE.md.
.PHONY: gate publish

gate:	## run the release gate on everything not yet on the public repo
	@git fetch -q public || true
	@if git rev-parse -q --verify public/main >/dev/null; then r=public/main..HEAD; else r=HEAD; fi; \
scripts/check-publish.sh $$r

publish:	## push main to the public repo after review
	@git fetch -q public || true
	@if git rev-parse -q --verify public/main >/dev/null; then r=public/main..HEAD; else r=HEAD; fi; \
echo "== Commits going public =="; git log --oneline $$r; \
echo "== Files changed =="; git diff --stat $$(git rev-parse -q --verify public/main || git hash-object -t tree /dev/null) HEAD; \
scripts/check-publish.sh $$r; \
read -p "Type yes to publish to the PUBLIC repo: " a; \
if [ "$$a" = "yes" ]; then git push public HEAD:main; else echo "Not published."; fi
