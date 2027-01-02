# Breathability test 3 (Steapex turquoise atas, putih FLAM bawah): 1080p60 SDR (bt709, H.264)
# guna: potong-dan-segerak-3.sh <steapex.mov> <putih.mov> <keluar.mp4>
# spray serentak pada 0:00.7, 0:01.7, 0:03.0; tiada pegun: main terus hingga 2 saat selepas spray ketiga habis (4.47s -> 6.47s)
set -e
A=$1; B=$2; O=$3
F="scale=1080:1920:flags=lanczos,format=yuv420p10le,setparams=range=tv:color_primaries=bt2020:color_trc=arib-std-b67:colorspace=bt2020nc,zscale=tin=arib-std-b67:min=bt2020nc:pin=bt2020:rin=tv:t=linear:npl=203,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p"
s(){ echo "[$1:v]trim=end_frame=$2,crop=2160:1200:0:2350,setpts=N/60/TB,fps=60,tpad=stop_mode=clone:stop=$(( $3-$2 )),trim=end_frame=$3[$4]"; }
u(){ echo "[$1:a]atrim=0:1.2,asetpts=PTS-STARTPTS,afade=t=out:st=1.17:d=0.03[$3];[$2:a]atrim=0:5.2667,asetpts=PTS-STARTPTS,afade=t=in:d=0.02,afade=t=out:st=5.1667:d=0.1,adelay=1200:all=1[$4]"; }
ffmpeg -v error -y -ss 10.095 -t 1.4 -i "$A" -ss 13.415 -t 5.6 -i "$A" -ss 9.695 -t 1.4 -i "$B" -ss 12.795 -t 5.6 -i "$B" \
 -filter_complex "$(s 0 72 72 a1);$(s 1 316 316 a2);$(s 2 72 72 b1);$(s 3 316 316 b2);[a1][a2]concat=n=2:v=1[a];[b1][b2]concat=n=2:v=1[b];[a]pad=2160:1220:0:0:black[c];[c][b]vstack,pad=2160:3840:0:710:black,$F[v];$(u 0 1 p q);$(u 2 3 r t);anullsrc=r=48000:cl=stereo,atrim=0:6.4667[z];[z][p][q][r][t]amix=inputs=5:normalize=0:duration=longest,volume=0.8,alimiter=limit=0.95:level=0,atrim=0:6.4667[au]" \
 -map "[v]" -map "[au]" -t 6.4667 -r 60 -c:v libx264 -preset slow -crf 12 -pix_fmt yuv420p -color_range tv -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:a aac -b:a 256k -movflags +faststart "$O"
