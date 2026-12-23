#!/bin/sh

usage() {
	progname="${0%**/}"
	echo "usage: $progname [-d dir] [-s hash] integration version hash" >&2
	exit 1
}

dirs=
sha=sha1
while getopts d: name; do
	case $name in
	d)	dirs="$OPTARG " ;;
	s)	sha="$OPTARG" ;;
	?)	usage ;;
	esac
done
shift $(($OPTIND - 1))

integration=${1:?missing integration}
version=${2:?missing version}
hash=${3:?missig commit hash}

if [ ! "$dirs" ]; then
	dirs="community enterprise"
fi

vcs=got
if [ -f .git ]; then vcs=git; fi

set -ex

branch() {
	set -ex
	if [ $vcs = got ]; then got br $1; return; fi
	git switch -c $1
}

commit() {
	set -ex
	msg="update $integration to $version"
	if [ $vcs = got ]; then got ci -m "$msg"; return; fi
	git commit -a -m "$msg"
}

branch "update/$integration-$version"

for dir in $dirs; do
	# assume sha1 hashes for now
	ed -s $dir/v1.1.0/$integration/recipe.yaml <<-EOF
	/version/c
	version: $integration/$version
	.
	/checksum/c
	checksum: $sha:$hash
	.
	wq
	EOF
done

commit
