#!/usr/bin/env bash

#################################################################
#								#
# Copyright (c) 2026 YottaDB LLC and/or its subsidiaries.	#
# All rights reserved.						#
#								#
#	This source code contains the intellectual property	#
#	of its copyright holder(s), and is made available	#
#	under a license.  If you do not know the terms of	#
#	the license, please stop and do not read further.	#
#								#
#################################################################

# Print the ref of the YDB repo that a pipeline job of this YDBEncrypt branch should use: that of the open YDB MR from a
# branch of the same name, if there is one, else "master". This lets a change that needs both repos be made in a YDB MR
# and a YDBEncrypt MR at the same time. The merge ref of an MR is the MR merged into its target branch, so it also has the
# changes made in the target branch after the MR branch was created. GitLab has no merge ref for an MR that has conflicts,
# so the MR branch itself is used then. Messages go to stderr, so a caller can use the output as is.

set -eu
set -o pipefail

ydb_repo="https://gitlab.com/YottaDB/DB/YDB.git"
branch="${CI_MERGE_REQUEST_SOURCE_BRANCH_NAME:-${CI_COMMIT_BRANCH:-master}}"
mr_id=""
if [ "$branch" != "master" ] ; then
	mr_id=$(wget -q -O - "https://gitlab.com/api/v4/projects/7957109/merge_requests?scope=all&state=opened&source_branch=$branch" | jq -r '.[0].iid // empty') || mr_id=""
fi
if [ -z "$mr_id" ] ; then
	echo "# No open YDB MR from branch $branch, so using the YDB master branch" >&2
	echo "master"
elif git ls-remote --exit-code "$ydb_repo" "refs/merge-requests/$mr_id/merge" > /dev/null ; then
	echo "# Using YDB MR !$mr_id from branch $branch, merged into its target branch" >&2
	echo "refs/merge-requests/$mr_id/merge"
else
	echo "# Using YDB MR !$mr_id from branch $branch (no merge ref, so the MR branch as is)" >&2
	echo "refs/merge-requests/$mr_id/head"
fi
