# SPDX-FileCopyrightText: Yorhel <projects@yorhel.nl>
# SPDX-License-Identifier: MIT

# Optional semi-standard Makefile with some handy tools.
# Ncdu itself can be built with just the zig build system.

ZIG ?= zig

PREFIX ?= /usr/local
BINDIR ?= ${PREFIX}/bin
MANDIR ?= ${PREFIX}/share/man/man1
ZIG_FLAGS ?= --release=fast -Dstrip

NCDU_VERSION=$(shell grep 'program_version = "' src/main.zig | sed -e 's/^.*"\(.\+\)".*$$/\1/')

.PHONY: build test
build: release

release:
	$(ZIG) build ${ZIG_FLAGS}

debug:
	$(ZIG) build

clean:
	rm -rf zig-cache zig-out

# ncdu-ShiftSelect: the binary and man page are installed as "ncdu-ss" so they
# never overwrite an existing ncdu. An "ncdu" -> "ncdu-ss" symlink is added
# depending on NCDU_LINK:
#   auto (default): only if no ncdu is found on PATH or in BINDIR
#   yes:            unless a different ncdu already exists in BINDIR
#   no:             never
# An existing file that isn't our own symlink is never overwritten, and
# uninstall only removes the symlinks if they still point to ncdu-ss.
NCDU_LINK ?= auto

install: install-bin install-doc

install-bin: release
	mkdir -p ${BINDIR}
	install -m0755 zig-out/bin/ncdu ${BINDIR}/ncdu-ss
	@if [ -e "${BINDIR}/ncdu" ] || [ -L "${BINDIR}/ncdu" ]; then \
		if [ "`readlink "${BINDIR}/ncdu"`" = ncdu-ss ]; then \
			echo "ncdu symlink already present: ${BINDIR}/ncdu -> ncdu-ss"; \
		else \
			echo "Not linking ncdu: ${BINDIR}/ncdu already exists. Run this fork as ncdu-ss."; \
		fi; \
	elif [ "${NCDU_LINK}" = no ]; then \
		echo "Not linking ncdu (NCDU_LINK=no). Run this fork as ncdu-ss."; \
	elif [ "${NCDU_LINK}" = auto ] && command -v ncdu >/dev/null 2>&1; then \
		echo "Not linking ncdu: found an existing one at `command -v ncdu`. Run this fork as ncdu-ss."; \
	else \
		ln -s ncdu-ss "${BINDIR}/ncdu" && echo "Linked ${BINDIR}/ncdu -> ncdu-ss"; \
	fi

install-doc:
	mkdir -p ${MANDIR}
	install -m0644 ncdu.1 ${MANDIR}/ncdu-ss.1
	@if [ "`readlink "${BINDIR}/ncdu" 2>/dev/null`" = ncdu-ss ] \
		&& ! [ -e "${MANDIR}/ncdu.1" ] && ! [ -L "${MANDIR}/ncdu.1" ]; then \
		ln -s ncdu-ss.1 "${MANDIR}/ncdu.1" && echo "Linked ${MANDIR}/ncdu.1 -> ncdu-ss.1"; \
	fi

uninstall: uninstall-bin uninstall-doc

# XXX: Ideally, these would also remove the directories created by 'install' if they are empty.
uninstall-bin:
	rm -f ${BINDIR}/ncdu-ss
	@if [ "`readlink "${BINDIR}/ncdu" 2>/dev/null`" = ncdu-ss ]; then \
		rm -f "${BINDIR}/ncdu" && echo "Removed ${BINDIR}/ncdu symlink"; \
	fi

uninstall-doc:
	rm -f ${MANDIR}/ncdu-ss.1
	@if [ "`readlink "${MANDIR}/ncdu.1" 2>/dev/null`" = ncdu-ss.1 ]; then \
		rm -f "${MANDIR}/ncdu.1" && echo "Removed ${MANDIR}/ncdu.1 symlink"; \
	fi

dist:
	rm -f ncdu-${NCDU_VERSION}.tar.gz
	mkdir ncdu-${NCDU_VERSION}
	for f in `git ls-files | grep -v ^\.gitignore`; do mkdir -p ncdu-${NCDU_VERSION}/`dirname $$f`; ln -s "`pwd`/$$f" ncdu-${NCDU_VERSION}/$$f; done
	tar -cophzf ncdu-${NCDU_VERSION}.tar.gz --sort=name ncdu-${NCDU_VERSION}
	rm -rf ncdu-${NCDU_VERSION}


# ASSUMPTION:
# - the ncurses source tree has been extracted into ncurses/
# - the zstd source tree has been extracted into zstd/
# Would be nicer to do all this with the Zig build system, but no way am I
# going to write build.zig's for these projects.
static-%.tar.gz:
	mkdir -p static-$*/nc static-$*/inst/pkg
	cp -R zstd/lib static-$*/zstd
	make -C static-$*/zstd -j8 libzstd.a V=1\
		ZSTD_LIB_DICTBUILDER=0\
		ZSTD_LIB_MINIFY=1\
		ZSTD_LIB_EXCLUDE_COMPRESSORS_DFAST_AND_UP=1\
		CC="${ZIG} cc --target=$*"\
		LD="${ZIG} cc --target=$*"\
		AR="${ZIG} ar" RANLIB="${ZIG} ranlib"
	cd static-$*/nc && ../../ncurses/configure --prefix="`pwd`/../inst"\
		--without-cxx --without-cxx-binding --without-ada --without-manpages --without-progs\
		--without-tests --disable-pc-files --without-pkg-config --without-shared --without-debug\
		--without-gpm --without-sysmouse --enable-widec --with-default-terminfo-dir=/usr/share/terminfo\
		--with-terminfo-dirs=/usr/share/terminfo:/lib/terminfo:/usr/local/share/terminfo\
		--with-fallbacks="screen linux vt100 xterm xterm-256color" --host=$*\
		CC="${ZIG} cc --target=$*"\
		LD="${ZIG} cc --target=$*"\
		AR="${ZIG} ar" RANLIB="${ZIG} ranlib"\
		CPPFLAGS=-D_GNU_SOURCE && make -j8
	@# zig-build - cleaner approach but doesn't work, results in a dynamically linked binary.
	@#cd static-$* && PKG_CONFIG_LIBDIR="`pwd`/inst/pkg" zig build -Dtarget=$*
	@#	--build-file ../build.zig --search-prefix inst/ --cache-dir zig -Drelease-fast=true
	@# Alternative approach, bypassing zig-build
	cd static-$* && ${ZIG} build-exe -target $*\
		-Inc/include -Izstd -lc nc/lib/libncursesw.a zstd/libzstd.a\
		--cache-dir zig-cache -static -fstrip -O ReleaseFast ../src/main.zig
	@# My system's strip can't deal with arm binaries and zig doesn't wrap a strip alternative.
	@# Whatever, just let it error for those.
	strip -R .eh_frame -R .eh_frame_hdr static-$*/main || true
	cd static-$* && mv main ncdu && tar -czf ../static-$*.tar.gz ncdu
	rm -rf static-$*

static-linux-x86_64: static-x86_64-linux-musl.tar.gz
	mv $< ncdu-${NCDU_VERSION}-linux-x86_64.tar.gz

static-linux-x86: static-x86-linux-musl.tar.gz
	mv $< ncdu-${NCDU_VERSION}-linux-x86.tar.gz

static-linux-aarch64: static-aarch64-linux-musl.tar.gz
	mv $< ncdu-${NCDU_VERSION}-linux-aarch64.tar.gz

static-linux-arm: static-arm-linux-musleabi.tar.gz
	mv $< ncdu-${NCDU_VERSION}-linux-arm.tar.gz

static:\
	static-linux-x86_64 \
	static-linux-x86 \
	static-linux-aarch64 \
	static-linux-arm

test:
	zig build test
	mandoc -T lint ncdu.1
	reuse lint
