#
# This script will build a complete self-hosted tmux installed in its own directory.
#
# No super user privilegies required. Local install (home dir, /tmp, /var/tmp, etc.) is supported aswell as global install in /usr/local.
#
# set 'target_dir' variable to the directory where you want 'bin/tmux' to reside.
#

set -x
target_dir=${HOME}/tmux

pkgconfig_release=0.29.2
pkgconfig_install=true

libncurses_release=6.3
libncurses_install=true

libopenssl_release=3.6.0
libopenssl_install=true

libevent_release=2.1.12
libevent_install=true

utf8proc_release=2.11.0
utf8proc_install=true

tmux_release=3.5a
tmux_install=true

if test x${pkgconfig_install} = xtrue; then
	rm -f pkg-config-${pkgconfig_release}.tar.gz
	curl -s -L -O https://pkg-config.freedesktop.org/releases/pkg-config-${pkgconfig_release}.tar.gz
	rm -rf pkg-config-${pkgconfig_release}
	tar -zxf pkg-config-${pkgconfig_release}.tar.gz
	cd pkg-config-${pkgconfig_release}
	CFLAGS="-Wno-int-conversion" CXXFLAGS="-Wno-int-conversion" ./configure --with-internal-glib --prefix=${target_dir}
	make
	make install
	cd ..
	rm -f pkg-config-${pkgconfig_release}.tar.gz
	rm -rf pkg-config-${pkgconfig_release}
fi

export PKG_CONFIG_PATH=${target_dir}/lib/pkgconfig
export PATH=${target_dir}/bin:$PATH

if test x${libncurses_install} = xtrue; then
	rm -f ncurses.tar.gz
	curl -s -L -O https://invisible-island.net/datafiles/release/ncurses.tar.gz
	rm -rf ncurses-${libncurses_release}
	tar -zxf ncurses.tar.gz
	cd ncurses-${libncurses_release}
	./configure --prefix=${target_dir} --with-shared --with-termlib --enable-pc-files --with-pkg-config-libdir=${target_dir}/lib/pkgconfig
	make
	make install
	cd ..
	rm -f ncurses.tar.gz
	rm -rf ncurses-${libncurses_release}
fi

if test x${libopenssl_install} = xtrue; then
	rm -f openssl-${libopenssl_release}.tar.gz
	curl -s -L -O https://github.com/openssl/openssl/releases/download/openssl-${libopenssl_release}/openssl-${libopenssl_release}.tar.gz
	rm -rf openssl-${libopenssl_release}
	tar -zxf openssl-${libopenssl_release}.tar.gz
	cd openssl-${libopenssl_release}
	./Configure --prefix=${target_dir} --openssldir=${target_dir}/ssl
	make
	make install
	cd ..
	rm -f openssl-${libopenssl_release}.tar.gz
	rm -rf openssl-${libopenssl_release}
fi

if test x${libevent_install} = xtrue; then
	rm -f libevent-${libevent_release}-stable.tar.gz
	curl -s -L -O https://github.com/libevent/libevent/releases/download/release-${libevent_release}-stable/libevent-${libevent_release}-stable.tar.gz
	rm -rf libevent-${libevent_release}-stable
	tar -zxf libevent-${libevent_release}-stable.tar.gz
	cd libevent-${libevent_release}-stable
	./configure --prefix=${target_dir} --enable-shared
	make
	make install
	cd ..
	rm -f libevent-${libevent_release}-stable.tar.gz
	rm -rf libevent-${libevent_release}-stable
fi

if test x${utf8proc_install} = xtrue; then
	rm -f v${utf8proc_release}.tar.gz
	curl -s -L -O https://github.com/JuliaStrings/utf8proc/archive/refs/tags/v${utf8proc_release}.tar.gz
	rm -rf utf8proc-${utf8proc_release}
	tar -zxf v${utf8proc_release}.tar.gz
	cd utf8proc-${utf8proc_release}
	make prefix=${target_dir}
	make prefix=${target_dir} install
	cd ..
	rm -f v${utf8proc_release}.tar.gz
	rm -rf utf8proc-${utf8proc_release}
fi

if test x${tmux_install} = xtrue; then
	rm -f tmux-${tmux_release}.tar.gz
	curl -s -L -O https://github.com/tmux/tmux/releases/download/${tmux_release}/tmux-${tmux_release}.tar.gz
	rm -rf tmux-${tmux_release}
	tar -zxf tmux-${tmux_release}.tar.gz
	cd tmux-${tmux_release}
	./configure --enable-utf8proc --prefix=${target_dir}
	make
	make install
	cd ..
	rm -f tmux-${tmux_release}.tar.gz
	rm -rf tmux-${tmux_release}
fi

set +x

echo
echo Build completed
echo
/bin/echo -n "Performing smoke test to assert that built binary is working and dynamic libraries can be resolved.. "
if test "x$(/Users/bjornl/Bjorn/scripts/tmux/bin/tmux -V)" = "xtmux ${tmux_release}"; then echo pass; else echo fail; fi

echo
echo =================================================================================================
echo
echo Add this to your .zshrc to enable \'tmux\' command:
echo
echo export PATH=${target_dir}/bin:\$PATH
echo
