# Breathability test atas/bawah pada kualiti asal: piksel 4K asal (tiada skala), HEVC 10-bit HLG, tiada ubah warna
# guna: potong-dan-segerak.sh <oren.mov> <putih.mov> <keluar.mp4>
set -e
A=$1; B=$2; O=$3
s(){ echo "[$1:v]trim=end_frame=$2,crop=2160:1200:0:2270,setpts=N/60/TB,fps=60,tpad=stop_mode=clone:stop=$(( $3-$2 )),trim=end_frame=$3[$4]"; }
ffmpeg -v error -y -ss 16.295 -t 1.8 -i "$A" -ss 17.93 -t 1.2 -i "$A" -ss 18.95 -t 0.8 -i "$A" -ss 14.82 -t 1.9 -i "$B" -ss 16.55 -t 1.4 -i "$B" -ss 17.70 -t 0.8 -i "$B" \
 -ss 16.295 -t 1.62 -i "$A" -ss 17.92 -t 1.0 -i "$A" -ss 18.94 -t 0.56 -i "$A" -ss 14.82 -t 3.43 -i "$B" \
 -filter_complex "$(s 0 97 104 a1);$(s 1 60 69 a2);$(s 2 33 219 a3);$(s 3 104 104 b1);$(s 4 69 69 b2);$(s 5 33 219 b3);[a1][a2][a3]concat=n=3:v=1[a];[b1][b2][b3]concat=n=3:v=1[b];[a]pad=2160:1220:0:0:black[c];[c][b]vstack,pad=2160:3840:0:710:black,format=yuv420p10le[v];[6:a]adelay=0:all=1[p];[7:a]adelay=1723:all=1[q];[8:a]afade=t=out:st=0.46:d=0.1,adelay=2873:all=1[r];[9:a]afade=t=out:st=3.33:d=0.1[s];[p][q][r][s]amix=inputs=4:normalize=0:duration=longest,volume=0.8,alimiter=limit=0.95:level=0,apad,atrim=0:6.5333[au]" \
 -map "[v]" -map "[au]" -t 6.5333 -r 60 -c:v libx265 -preset fast -crf 10 -pix_fmt yuv420p10le -tag:v hvc1 \
 -x265-params "log-level=error:colorprim=bt2020:transfer=arib-std-b67:colormatrix=bt2020nc:range=limited:hdr10-opt=0" \
 -color_range tv -colorspace bt2020nc -color_primaries bt2020 -color_trc arib-std-b67 -c:a aac -b:a 256k -movflags +faststart "$O"
