# Breathability test 2 (putih-hijau atas, putih FLAM bawah): format sama, piksel 4K asal (tiada skala), HEVC 10-bit HLG
# guna: potong-dan-segerak-2.sh <putih-hijau.mov> <putih.mov> <keluar.mp4> [1080]
# spray serentak pada 0:00.7, 0:01.7, 0:02.9; pegun dari 0:03.4 (0.55 saat selepas spray ketiga)
set -e
A=$1; B=$2; O=$3
if [ "$4" = 1080 ]; then  # 1080p60 SDR (bt709, H.264)
  F="scale=1080:1920:flags=lanczos,format=yuv420p10le,setparams=range=tv:color_primaries=bt2020:color_trc=arib-std-b67:colorspace=bt2020nc,zscale=tin=arib-std-b67:min=bt2020nc:pin=bt2020:rin=tv:t=linear:npl=203,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p"
  E=(-c:v libx264 -preset slow -crf 12 -pix_fmt yuv420p -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709)
else  # 4K HDR asal
  F="format=yuv420p10le"
  E=(-c:v libx265 -preset fast -crf 10 -pix_fmt yuv420p10le -tag:v hvc1 -x265-params "log-level=error:colorprim=bt2020:transfer=arib-std-b67:colormatrix=bt2020nc:range=limited:hdr10-opt=0" -color_range tv -colorspace bt2020nc -color_primaries bt2020 -color_trc arib-std-b67)
fi
s(){ echo "[$1:v]trim=end_frame=$2,crop=2160:1200:0:2350,setpts=N/60/TB,fps=60,tpad=stop_mode=clone:stop=$(( $3-$2 )),trim=end_frame=$3[$4]"; }
ffmpeg -v error -y -ss 6.72 -t 1.9 -i "$A" -ss 8.37 -t 1.3 -i "$A" -ss 9.39 -t 0.9 -i "$A" -ss 20.45 -t 3.7 -i "$B" \
 -ss 6.72 -t 1.65 -i "$A" -ss 8.37 -t 1.02 -i "$A" -ss 9.39 -t 0.6 -i "$A" -ss 20.45 -t 3.42 -i "$B" \
 -filter_complex "$(s 0 99 101 a1);$(s 1 61 68 a2);$(s 2 36 223 a3);$(s 3 205 392 b);[a1][a2][a3]concat=n=3:v=1[a];[a]pad=2160:1220:0:0:black[c];[c][b]vstack,pad=2160:3840:0:710:black,$F[v];[4:a]adelay=0:all=1[p];[5:a]adelay=1683:all=1[q];[6:a]afade=t=out:st=0.5:d=0.1,adelay=2817:all=1[r];[7:a]afade=t=out:st=3.32:d=0.1[s];[p][q][r][s]amix=inputs=4:normalize=0:duration=longest,volume=0.8,alimiter=limit=0.95:level=0,apad,atrim=0:6.5333[au]" \
 -map "[v]" -map "[au]" -t 6.5333 -r 60 "${E[@]}" -c:a aac -b:a 256k -movflags +faststart "$O"
