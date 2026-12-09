#!/bin/sh
# check_bios.sh - MiSTer BIOS scanner
# 136 BIOS entries, last updated 2026-12-07
#
# Checks your MiSTer SD card for missing or mismatched BIOS files
# and writes a report to /media/fat/bios_report.txt.
#
# Install:
#   wget -O /media/fat/Scripts/check_bios.sh \
#     https://raw.githubusercontent.com/Takiiiiiii/MiSTerFPGA-BIOS/main/scripts/check_bios.sh
#   sh /media/fat/Scripts/check_bios.sh

# 20260406: Add bootrom fallback with /games priority (Tonton)

MIST="/media/fat"
GAMES_DIR="${GAMES_DIR:-$MIST/games}"
REPORT="${REPORT:-$MIST/bios_report.txt}"

# Format: "<core>|<filename>|<target_path_relative_to_games>|<size>|<md5>"
ENTRIES="
3DO|boot.rom|3DO/boot.rom|1048576|f47264dd47fe30f73ab3c010015c155b
3DO|kanji.rom|3DO/kanji.rom|1048576|c23fb5d5e6bb1c240d02cf968972be37
Apple-IIgs|boot.rom|Apple-IIgs/boot.rom|262144|ba89edf2729a28a17cd9e0f7a0ac9a39
Apple-IIgs|boot1.rom|Apple-IIgs/boot1.rom|131072|20a0334c447cb069a040ae5be1d938df
Astrocade|boot.rom|Astrocade/boot.rom|8192|7d25a26e5c4841b364cfe6b1735eaf03
AtariLynx|boot.rom|AtariLynx/boot.rom|512|fcd403db69f54290b51035d82f835e7b
BasicMasterL3|boot0.rom|BasicMasterL3/boot0.rom|163840|e2ea99b7b37ab66107231dad9dd2ea30
Casio_PV-2000|boot0.rom|Casio_PV-2000/boot0.rom|16384|558540c5c6f776d88a897f2f3b8fec8f
CD-i|boot0.rom|CD-i/boot0.rom|524288|ac0d468be366779c9df633be98da250a
CD-i|boot1.rom|CD-i/boot1.rom|8192|3d20cf7550f1b723158b42a1fd5bac62
CD-i|boot2.rom|CD-i/boot2.rom|131072|9694c466f9b65c1990a81b7a6280546b
CoCo2|boot0.rom|CoCo2/boot0.rom|16384|f5e679112e6336dc52f63590f3c31549
CoCo2|boot1.rom|CoCo2/boot1.rom|16384|3420b96031078a4ef408cad7bf21a33f
CoCo2|boot2.rom|CoCo2/boot2.rom|32768|09ae1c1b06b1191497c0cfe8d6feb5a6
CoCo2|boot3.rom|CoCo2/boot3.rom|24576|01fab1819c212cf509eed605d66d9941
COCO3|boot0.rom|COCO3/boot0.rom|32768|7233c6c429f3ce1c7392f28a933e0b6f
COCO3|boot1.rom|COCO3/boot1.rom|8192|8cab28f4b7311b8df63c07bb3b59bfd5
COCO3|boot2.rom|COCO3/boot2.rom|8192|171fb7a5d3b808565295b45c773abaaf
COSMAC-VIP|boot0.rom|COSMAC-VIP/boot0.rom|512|acaa27327d868fded325f212ee97850a
COSMAC-VIP|boot1.rom|COSMAC-VIP/boot1.rom|512|0590cecd0fe4fb3ba50e20762b70baa6
CreatiVision|boot.rom|CreatiVision/boot.rom|16384|4dfadfb1158f84e2df2b85b13f303986
EXL100|boot.rom|EXL100/boot.rom|144896|3545099cec8ce7d5dfc28ccc2f542022
EXL100|boot2.vhd|EXL100/boot2.vhd|16384|ce338fe6899778aacfc28414f2d9498b
FM-7|boot.rom|FM-7/boot.rom|131072|a330817f8f7ced752a7bcc8dfba8fd2e
FM-7|boot1.rom|FM-7/boot1.rom|196608|ca6ec60febc9003eb079923bea694d02
Gamate|boot.rom|Gamate/boot.rom|4096|ef67993a94503c4b7798b5901c7dda52
GAMEBOY|boot1.rom|GAMEBOY/boot1.rom|2304|dbfce9db9deaa2567f6a84fde55f9680
GameCom|boot.rom|GameCom/boot.rom|262144|3f2178d717dd309ed7424d49ef92987f
GameKing|boot.rom|GameKing/boot.rom|524288|1c7e3cb2df4af8ce3eff187c4155d1a7
GBA|boot.rom|GBA/boot.rom|16384|a860e8c0b6d573d191e4ec7db1b1e4f6
Geneve|boot.rom|Geneve/boot.rom|655360|5516979f7d7a92996477df6ff7134d90
Hector|boot.rom|Hector/boot.rom|163840|6ae4781c9ffd9d235a05847abce62d50
HP9K385|boot0.rom|HP9K385/boot0.rom|131072|10f0c799ea37f6234d844cd18fa51c30
HP9K385|boot1.rom|HP9K385/boot1.rom|32768|7dc57481e2a6c776db325f55cbac81c6
HP9K385|boot2.rom|HP9K385/boot2.rom|2048|ac077ce26051c558c57f09dbd204f878
HP9K715|boot.rom|HP9K715/boot.rom|258728|c11dd65c6ecb716f70021583d080d83c
Hyperion|boot.rom|Hyperion/boot.rom|20480|c080dff07d202b7e2178c65bf710fe90
Intellivision|boot0.rom|Intellivision/boot0.rom|8192|62e761035cb657903761800f4437b8af
Intellivision|boot1.rom|Intellivision/boot1.rom|2048|0cd5946c6473e42e8e4c2137785e427f
Intellivision|boot2.rom|Intellivision/boot2.rom|2048|d5530f74681ec6e0f282dab42e6b1c5f
Intellivision|boot3.rom|Intellivision/boot3.rom|24576|2e72a9a2b897d330a35c8b07a6146c52
Interact|boot.rom|Interact/boot.rom|2048|aa9fb0e9697a009dfb9d876351dd8f48
Jaguar|boot.rom|Jaguar/boot.rom|131072|6e844759720226e58d55ecaf33608a13
Jaguar|boot1.rom|Jaguar/boot1.rom|262144|18f0741bdb8bb9b6bb99393cb90426a2
Jaguar|boot2.rom|Jaguar/boot2.rom|131072|4af00f1c26898cf04585e1693d25faba
Laser500|boot.rom|Laser500/boot.rom|32768|9d5ee22527ff1a845214761d31a3b89a
Loopy|boot0.rom|Loopy/boot0.rom|32768|d527e3ed1bf9bd0661154c202a65c5bd
Loopy|boot1.rom|Loopy/boot1.rom|524288|c0f1c899c9ca098663d046d60779711d
MacLC|boot0.rom|MacLC/boot0.rom|524288|d873ea4ccdede773660787d9261ff267
MacQuadra800|boot0.rom|MacQuadra800/boot0.rom|1048576|94017d3dd800f1ac5aed2e10462fcd45
Marty|mrom.m36|Marty/mrom.m36|2097152|2ea2d6e18a6ec4cae998be5599fa69de
Marty|mrom.m37|Marty/mrom.m37|2097152|609d6356ac4b950238339772199266ce
MegaCD|boot.rom|MegaCD/boot.rom|131072|14db9657bbaa6fbb9249752424dc0ce4
MegaCD|cd_bios.rom|MegaCD/Europe/cd_bios.rom|131072|9b562ebf2d095bf1dabadbc1881f519a
MegaCD|cd_bios.rom|MegaCD/Japan/cd_bios.rom|131072|683a8a9e273662561172468dfa2858eb
MegaCD|cd_bios.rom|MegaCD/USA/cd_bios.rom|131072|310a9081d2edf2d316ab38813136725e
MSX1|boot.rom|MSX1/boot.rom|32768|a0452dbf5ace7d2e49d0a8029efed09a
MTX512|boot.rom|MTX512/boot.rom|8192|69573163aba772d60423ceb90832ce95
MTX512|boot1.rom|MTX512/boot1.rom|8192|7199b5024ed705a3af3e9e06fd069137
MTX512|boot2.rom|MTX512/boot2.rom|8192|14ed3cb6e494d01aa320d9d2f1d87ce0
MTX512|boot3.rom|MTX512/boot3.rom|24576|c6f33f96f5a08d21ac9b6cbb789452f3
N64|boot.rom|N64/boot.rom|1984|5c124e7948ada85da603a522782940d0
N64|boot1.rom|N64/boot1.rom|1984|d4232dc935cad0650ac2664d52281f3a
N64|boot3.rom|N64/boot3.rom|4194304|8d3d9f294b6e174bc7b1d2fd1c727530
N64|boot4.rom|N64/boot4.rom|4194304|aad37b1492886b892f1821f37fd3ae34
N64|boot5.rom|N64/boot5.rom|4194304|37c36e4286d36892a9fc70eafe4104be
NEOGEO|000-lo.lo|NEOGEO/000-lo.lo|131072|fc7599f3f871578fe9a0453662d1c966
NEOGEO|neo-epo.sp1|NEOGEO/neo-epo.sp1|131072|b11751ad42879c461d64ad2b7b2b0129
NEOGEO|sfix.sfix|NEOGEO/sfix.sfix|131072|aa2b5d0eae4158ffc0d7d63481c7830b
NEOGEO|sp-s2.sp1|NEOGEO/sp-s2.sp1|131072|2968f59f44bf328639aa79391aeeeab4
NeoGeo-CD|neocd.bin|NeoGeo-CD/neocd.bin|524288|f39572af7584cb5b3f70ae8cc848aba2
NeoGeo-CD|top-sp1.bin|NeoGeo-CD/top-sp1.bin|524288|122aee210324c72e8a11116e6ef9c0d0
NES|boot0.rom|NES/boot0.rom|8192|ca30b50f880eb660a320674ed365ef7a
NGPC|boot0.rom|NGPC/boot0.rom|65536|3655aacebb43a963607d4cf821fc1301
NGPC|boot1.rom|NGPC/boot1.rom|65536|d87d876c4391935c9d48ef352a3ff02d
Osborne|boot0.rom|Osborne/boot0.rom|4096|6d7e15506677957c38af477c5c716269
P2000T|boot0.rom|P2000T/boot0.rom|4096|2a9c5b22537738b66f4e619734318c15
P2000T|boot1.rom|P2000T/boot1.rom|16384|2191811aa64f8e7f273ce0f462374728
P2000T|boot2.rom|P2000T/boot2.rom|3072|1f3464d4ed305794b57a8bbbb361afcf
Pasopia7|boot.rom|Pasopia7/boot.rom|53248|a6f6ec3e507e4058baf54bce4fdb37f5
Pasopia7|boot1.rom|Pasopia7/boot1.rom|34816|8868938d294bdbf9cf482d447fe352da
Pasopia7|boot2.rom|Pasopia7/boot2.rom|131072|00d4413007d66b30941245ceeff9dccd
PC6001|boot.rom|PC6001/boot.rom|22528|02b39b00473e217a5163c4175ee1a63f
PC6001|boot1.rom|PC6001/boot1.rom|98304|13aecb7741c7afbe863bff09d0e6ad84
PC6001|boot2.rom|PC6001/boot2.rom|98304|6a34bc93ba9344fb80ca379ccc2c1821
PC6001|boot3.rom|PC6001/boot3.rom|147456|b67de64135bbc4f5f3b52a879aec6cfd
PC8001|boot.rom|PC8001/boot.rom|28672|39cb2aef90f58ffafb4102f2f84a2bda
PC8001|boot1.rom|PC8001/boot1.rom|163840|5b6a8c13cd5e9cf21221829a2b4b3295
PC8001|boot2.rom|PC8001/boot2.rom|262144|9a855f1d4714892c2db501225399d50a
PC8801|boot.rom|PC8801/boot.rom|393216|9f3ec09d19a0768f01fdbf2826ed3253
PCFX|boot.rom|PCFX/boot.rom|1048576|8eedd3db0d1a3ba496d8f4ce3433bc63
Pippin|boot.rom|Pippin/boot.rom|4194304|a52528e9ce8c35df485ebaa8000bfc93
PocketChallengeV2|boot.rom|PocketChallengeV2/boot.rom|4096|54b915694731cc22e07d3fb8a00ee2db
PocketChallengeV2|boot1.rom|PocketChallengeV2/boot1.rom|8192|880893bd5a7d53fff826bd76a83d566e
PokemonMini|boot.rom|PokemonMini/boot.rom|4096|1e4fb124a3a886865acb574f388c803d
PSX|boot.rom|PSX/boot.rom|524288|1e68c231d0896b7eadcad1d7d8e76129
PSX|boot1.rom|PSX/boot1.rom|524288|8e4c14f567745eff2f0408c8129f72a6
PSX|boot2.rom|PSX/boot2.rom|524288|b9d9a0286c33dc6b7237bb13cd46fdee
PSX|sbi.zip|PSX/sbi.zip|218953|706d60ab2dfdbfdd53be2069cb85a1fe
Saturn|boot.rom|Saturn/boot.rom|524288|0306c0e408d6682dd2d86324bd4ac661
SC3000|boot0.rom|SC3000/boot0.rom|8192|561b362f9aa4cbcb240461abf83c2e0d
SC3000|boot1.rom|SC3000/boot1.rom|16384|cba9c69675bb921aa07050fd2a2dbecb
SCV|boot.rom|SCV/boot.rom|6144|b596975be2e0360232bbeb1e492ab873
SGB|Super Game Boy 2.sfc|SGB/Super Game Boy 2.sfc|524288|8ecd73eb4edf7ed7e81aef1be80031d5
SGB|Super Game Boy.sfc|SGB/Super Game Boy.sfc|262144|b15ddb15721c657d82c5bab6db982ee9
SGIIndy|boot.rom|SGIIndy/boot.rom|524288|11bb4acd64fb7c79c985d3d09390668b
SharpX1|boot.rom|SharpX1/boot.rom|36864|a028f990cd1f4dbaa72ed8da771916be
SharpX1|boot1.rom|SharpX1/boot1.rom|8192|ba7285001eed1ba235ed6de199cf4cb5
SharpX1|boot2.rom|SharpX1/boot2.rom|4096|eeeea1cd29c6e0e8b094790ae969bfa7
SharpX1|boot3.rom|SharpX1/boot3.rom|262144|fd90317193bb20c8045bf6eebc921919
SNES|bsx_bios.rom|SNES/bsx_bios.rom|1048576|96cf17bf589fcbfa6f8de2dc84f19fa2
SonySMC777|boot.rom|SonySMC777/boot.rom|160768|c498b19eb3fbee0748819e702fb49634
Studio-II|boot0.rom|Studio-II/boot0.rom|2048|b37205bf19b197682f00619d05da194b
Studio-II|boot1.rom|Studio-II/boot1.rom|4096|a6b94e449bc9ec58a30e1f75d590c558
Studio-II|boot2.rom|Studio-II/boot2.rom|4096|849a484aa4b2784ece5c35c39d9d51a8
Studio-II|boot3.rom|Studio-II/boot3.rom|2048|aeec6fe3934481e20eb7db6d5ff56a54
Studio-II|chip8.bin|Studio-II/chip8.bin|768|9f037435b6721be9ee91dc93293e52ce
Studio-II|openstudio2.bin|Studio-II/openstudio2.bin|2048|000d3330df9fcf05a009fd428efecdce
Sun-2|boot0.rom|Sun-2/boot0.rom|32768|7c3c88f21e215bb41c88abd8b70e2d9e
Sun-3|boot0.rom|Sun-3/boot0.rom|65536|b28fad5cdf2ed937cfa87d8808514b40
SunSparcStation|boot.rom|SunSparcStation/boot.rom|398064|72d937eaa78917a72d15a073d141b526
SunSparcStation|SunOBP.rom|SunSparcStation/SunOBP.rom|524288|910bd7306fcec38361fc4c3a2be50fa0
SuperAcan|boot0.rom|SuperAcan/boot0.rom|4096|53c4343e062bb3b337370bbb58e64d16
SuperAcan|boot1.rom|SuperAcan/boot1.rom|8192|c5bab9c8148578cda8a7bc6098e7fb52
SuperAcan|boot2.rom|SuperAcan/boot2.rom|8192|3938e12dae1845046b3f2fa023a6a56a
SVI328|boot.rom|SVI328/boot.rom|32768|352f054ab09605070bdff49d73f335cc
SVI328|boot1.rom|SVI328/boot1.rom|4096|82f7bc9c08f43db1d79bcb565a0de12b
TGFX16-CD|cd_bios.rom|TGFX16-CD/cd_bios.rom|262144|98d43a097a165b03df170fd5c2ad2c2f
TI-99_4A|boot0.rom|TI-99_4A/boot0.rom|196608|a75bb208176c0aed1b6a04b2dcf4770c
VG5000|boot.rom|VG5000/boot.rom|16384|3ae782f831cd4501215c70c8aaa5fea2
VideoBrain|boot0.rom|VideoBrain/boot0.rom|4096|e1e7f6120eb8e23ca5c63b4246f04f18
VideoBrain|boot1.rom|VideoBrain/boot1.rom|2048|41de2bceffb8257930a16e03fc431550
WonderSwan|boot.rom|WonderSwan/boot.rom|4096|54b915694731cc22e07d3fb8a00ee2db
WonderSwan|boot1.rom|WonderSwan/boot1.rom|8192|880893bd5a7d53fff826bd76a83d566e
WonderSwanColor|boot.rom|WonderSwanColor/boot.rom|4096|54b915694731cc22e07d3fb8a00ee2db
WonderSwanColor|boot1.rom|WonderSwanColor/boot1.rom|8192|880893bd5a7d53fff826bd76a83d566e
"


# Runtime

if ! command -v md5sum >/dev/null 2>&1; then
    echo "error: md5sum not found" >&2
    exit 1
fi

present_list=""
missing_list=""
wrong_list=""

IFS_BAK=$IFS
IFS='
'
for line in $ENTRIES; do
    [ -z "$line" ] && continue
    core=$(echo "$line" | cut -d'|' -f1)
    filename=$(echo "$line" | cut -d'|' -f2)
    rel=$(echo "$line" | cut -d'|' -f3)
    expected_size=$(echo "$line" | cut -d'|' -f4)
    expected_md5=$(echo "$line" | cut -d'|' -f5)
    full_path="$GAMES_DIR/$rel"
    alt="${core}.rom"
    alt_path="$MIST/bootrom/$alt"
    check_path="$full_path"

    if [ ! -f "$full_path" ]; then
        check_path="$alt_path"
        if [ ! -f "$alt_path" ]; then
            missing_list="$missing_list$core|$filename|$rel|$expected_size|$expected_md5
            "
            continue
        fi
    fi

    actual_md5=$(md5sum "$check_path" 2>/dev/null | cut -d' ' -f1)
    if [ "$actual_md5" = "$expected_md5" ]; then
        present_list="$present_list$core|$filename
"
    else
        wrong_list="$wrong_list$core|$filename|$rel|$expected_md5|$actual_md5
"
    fi
done
IFS=$IFS_BAK

# Write report

{
    echo "MiSTer BIOS Scan Report"
    echo "======================="
    echo "Scanned: $GAMES_DIR"
    echo "Date:    $(date)"
    echo ""

    present_count=$(printf "%s" "$present_list" | awk 'NF>0{c++} END{print c+0}')
    missing_count=$(printf "%s" "$missing_list" | awk 'NF>0{c++} END{print c+0}')
    wrong_count=$(printf "%s" "$wrong_list" | awk 'NF>0{c++} END{print c+0}')

    echo "SUMMARY"
    echo "-------"
    echo "  Present & correct: $present_count"
    echo "  Missing:           $missing_count"
    echo "  Wrong hash:        $wrong_count"
    echo ""

    if [ "$missing_count" -gt 0 ]; then
        echo "MISSING FILES (google the MD5 hash to find copies)"
        echo "---------------------------------------------------"
        IFS='
'
        for line in $missing_list; do
            [ -z "$line" ] && continue
            core=$(echo "$line" | cut -d'|' -f1)
            filename=$(echo "$line" | cut -d'|' -f2)
            rel=$(echo "$line" | cut -d'|' -f3)
            size=$(echo "$line" | cut -d'|' -f4)
            md5=$(echo "$line" | cut -d'|' -f5)
            echo "  [$core] $filename"
            echo "    path: games/$rel"
            echo "    size: $size bytes"
            echo "    md5:  $md5"
            echo ""
        done
        IFS=$IFS_BAK
    fi

    if [ "$wrong_count" -gt 0 ]; then
        echo "WRONG HASH (file present but does not match expected MD5)"
        echo "----------------------------------------------------------"
        IFS='
'
        for line in $wrong_list; do
            [ -z "$line" ] && continue
            core=$(echo "$line" | cut -d'|' -f1)
            filename=$(echo "$line" | cut -d'|' -f2)
            rel=$(echo "$line" | cut -d'|' -f3)
            expected=$(echo "$line" | cut -d'|' -f4)
            actual=$(echo "$line" | cut -d'|' -f5)
            echo "  [$core] $filename (games/$rel)"
            echo "    expected: $expected"
            echo "    actual:   $actual"
            echo ""
        done
        IFS=$IFS_BAK
    fi

    echo ""
    echo "For the interactive checker, visit:"
    echo "  https://takiiiiiii.github.io/MiSTerFPGA-BIOS/"
} > "$REPORT"

# Print results to terminal
echo ""
if [ "$missing_count" -eq 0 ] && [ "$wrong_count" -eq 0 ]; then
    echo "All $present_count BIOS files present and verified."
else
    if [ "$missing_count" -gt 0 ]; then
        echo "MISSING:"
        IFS='
'
        for line in $missing_list; do
            [ -z "$line" ] && continue
            core=$(echo "$line" | cut -d'|' -f1)
            filename=$(echo "$line" | cut -d'|' -f2)
            printf "  %-18s %s\n" "[$core]" "$filename"
        done
        IFS=$IFS_BAK
    fi
    if [ "$wrong_count" -gt 0 ]; then
        echo "WRONG HASH:"
        IFS='
'
        for line in $wrong_list; do
            [ -z "$line" ] && continue
            core=$(echo "$line" | cut -d'|' -f1)
            filename=$(echo "$line" | cut -d'|' -f2)
            printf "  %-18s %s\n" "[$core]" "$filename"
        done
        IFS=$IFS_BAK
    fi
    echo ""
    echo "$present_count ok / $missing_count missing / $wrong_count wrong"
fi
echo "Full report: $REPORT"
