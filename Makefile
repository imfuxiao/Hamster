.PHONY: schema cleanSchema

mkfile_path := $(abspath $(lastword $(MAKEFILE_LIST)))
mkfile_dir := $(dir $(mkfile_path))
schema: cleanSchema
	bash ./InputSchemaBuild.sh
cleanSchema:
	rm -rf .tmp Resources/SharedSupport/*.zip
