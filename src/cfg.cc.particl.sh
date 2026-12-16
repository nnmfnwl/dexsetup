cc_setup_helper_version="20210827"

# include defaults
source "$(dirname "${BASH_SOURCE[0]}")/cfg.cc.defaults.sh" || exit 1

cc_ticker="PART"
cc_bin_file_name_prefix="particl"
cc_gui_cfg_dir_name="Particl"

cc_install_dir_path_default="particl"
cc_chain_dir_path_default="~/.particl"
cc_wallet_name_default="wallet_part_dex"
cc_conf_name_default="particl.conf"

cc_download_url_x86_64="https://github.com/particl/particl-core/releases/download/v23.2.13.1/particl-23.2.13.1-x86_64-linux-gnu.tar.gz"
cc_download_sha512sum_x86_64="5854332c514a1874005e311e82c8440789b048e7b3fa4f637d9fc6ca6eabea65910d809b454de8ccfece16faa818df626f8a5914a72272882e578d664a17c388"
cc_download_sha256sum_x86_64="3b56e041b3fe5db75efe44b702214849036536b3c3a8317b00ec3a65f5a6ab34"

cc_download_url_i686=""
cc_download_sha512sum_i686=""

cc_download_url_arm=""
cc_download_sha512sum_arm=""

cc_download_url_aarch64=""
cc_download_sha512sum_aarch64=""

cc_download_extracted_bin_files_dir="particl-23.2.13.1/bin"

export CC=clang
export CXX=clang++

cc_firejail_make_args=''

cc_firejail_profile_add=''

cc_git_src_url="https://github.com/particl/particl-core.git"
cc_git_src_branch="v23.2.13.1"
cc_git_commit_id="936b704832519b73865451db794b7eff0281d09b"

cc_command_pre_depends='
filepath="depends/packages/bdb.mk" &&
strsearch="_config_opts_linux" &&
stradd="\$(package)_cflags+=-Wno-error=implicit-function-declaration" &&
((cat ${filepath} | grep "${stradd}") || sed -i -e "/${strsearch}/ a ${stradd}" ${filepath})
'

cc_make_depends="bdb"
cc_make_depends_debian12="${cc_make_depends}"
cc_make_depends_debian13="${cc_make_depends}"
cc_make_depends_ubuntu24="${cc_make_depends}"
cc_make_depends_ubuntu25="${cc_make_depends}"

cc_command_configure='
./configure --quiet
LDFLAGS="-L`pwd`/depends/${cc_archdir}/lib/"
CPPFLAGS="-I`pwd`/depends/${cc_archdir}/include/"
CXXFLAGS="-O3 -march=native"
--disable-bench --disable-gui-tests --disable-tests
--enable-reduce-exports --without-miniupnpc --without-zmq
--with-gui=auto
'
cc_command_configure_debian12="${cc_command_configure}"
cc_command_configure_debian13="${cc_command_configure}"
cc_command_configure_ubuntu24="${cc_command_configure}"
cc_command_configure_ubuntu25="${cc_command_configure}"

# HINT >> add to above configure parameter to compile with debug symbols >>
# --enable-debug

cc_command_pre_make='
filepath="src/support/lockedpool.cpp" &&
strsearch="#include <algorithm>" &&
stradd="#include <stdexcept>" &&
((cat ${filepath} | grep "${stradd}") || sed -i -e "/${strsearch}/ a ${stradd}" ${filepath}) &&

filepath="src/util/bip32.h" &&
strsearch="#include <vector>" &&
stradd="#include <cstdint>" &&
((cat ${filepath} | grep "${stradd}") || sed -i -e "/${strsearch}/ a ${stradd}" ${filepath}) &&

filepath="src/key/mnemonic.h" &&
strsearch="#include <vector>" &&
stradd="#include <cstdint>" &&
((cat ${filepath} | grep "${stradd}") || sed -i -e "/${strsearch}/ a ${stradd}" ${filepath})
'

cc_command_post_make=''

# conf file will scanned and comment existing conflist lines
# config to add be be line by line evaluated and added

cc_port=51738
cc_rpcport=51735
cc_rpcuser="BlockDXParticl"
#~ cc_rpcpassword=`cat /dev/urandom | tr -dc "a-zA-Z0-9" | fold -w 32 | head -n 1`
cc_rpcpassword=`tr -dc A-Za-z0-9 </dev/urandom | head -c 32`

# lines will eval before add
cc_main_cfg_add='
server=1
listen=1
port=${cc_port}

rpcbind=127.0.0.1
rpcallowip=127.0.0.1
rpcport=${cc_rpcport}
rpcuser=${cc_rpcuser}
rpcpassword=${cc_rpcpassword}

listenonion=0
onlynet=ipv6
onlynet=ipv4=multi
onlynet=onion=multi

onion=127.0.0.1:9050
bind=127.0.0.1
bantime=180

maxconnections=7
maxuploadtarget=777

txindex=1

addresstype=legacy
changetype=legacy
'

cc_xbridge_cfg_add='
Title=Particl
Address=
Ip=127.0.0.1
Port=${cc_rpcport}
Username=${cc_rpcuser}
Password=${cc_rpcpassword}
AddressPrefix=56
ScriptPrefix=60
SecretPrefix=108
COIN=100000000
MinimumAmount=0
TxVersion=160
DustAmount=0
CreateTxMethod=PART
GetNewKeySupported=true
ImportWithNoScanSupported=true
MinTxFee=10000
BlockTime=120
FeePerByte=500
Confirmations=0
'

# list of incompatible CLI commands surrounded with spaces
cc_cli_not_compatible='
 unlock.new 
 getstakingstatus 
 getstakereport 
'

cc_cli_add=(
'unlock.full'
'./cli walletpassphrase \"\$(read -sp pwd:\  undo; echo \$undo;undo=)\" 9999999999'

'unlock.staking.only'
'./cli walletpassphrase \"\$(read -sp pwd:\  undo; echo \$undo;undo=)\" 9999999999 true'

'addnode.onetry.auto'
'./cli addnode "[2001:470:7c:c2::4962]:51738" onetry
./cli addnode ":51738" onetry

'
)
