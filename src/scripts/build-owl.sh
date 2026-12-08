set -e

# convert schema to owl and merge with fovt
uv run gen-owl ../schema/trait-value.yml > temp/schema.tmp.ttl
robot merge -I http://purl.obolibrary.org/obo/fovt.owl -i  temp/schema.tmp.ttl -o temp/traitvalue.tmp.ttl 

# convert pun_as annotations to punning statements and merge with trait value ontology
uv run ./pun-annotations-to-ttl.py ../schema/trait-value.yml > temp/pun.tmp.ttl
robot merge -i temp/traitvalue.tmp.ttl -i temp/pun.tmp.ttl -o temp/traitvalue.ttl