.PHONY: test check-clean release

test:
	tests/test.sh

CATV := npx -y commit-and-tag-version@13.3.0

check-clean:
	@test -z "$$(git status --porcelain)" || { echo "ERROR: hay cambios sin commitear; commitea antes de la release"; exit 1; }

release: check-clean
	$(CATV)
	git push --follow-tags
