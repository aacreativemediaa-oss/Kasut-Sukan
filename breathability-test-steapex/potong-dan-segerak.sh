set -e
cd /tmp/claude-0/s/972062570684/scratchpad; P=hf/projbt
G="crop=2160:1282:0:2290,scale=960:570:flags=lanczos,eq=saturation=1.1,format=yuv420p"
seg(){ # kasut idx mula frame_hidup jumlah
 ffmpeg -v error -y -ss $3 -i bt/$1/video.mov -an -vf "trim=end_frame=$4,$G,setpts=N/60/TB,fps=60,tpad=stop_mode=clone:stop=$(( $5-$4 ))" -r 60 -c:v libx264 -qp 0 -preset ultrafast bt/w/s_$1$2.mkv; }
seg a 1 16.295 97 104 & seg a 2 17.93 60 69 & seg a 3 18.95 33 219 & wait
seg b 1 14.82 104 104 & seg b 2 16.55 69 69 & seg b 3 17.70 33 219 & wait
for k in a b; do for i in 1 2 3; do echo -n "$k$i=$(ffprobe -v error -count_packets -select_streams v -show_entries stream=nb_read_packets -of csv=p=0 bt/w/s_$k$i.mkv) "; done; done; echo
ffmpeg -v error -y -i bt/w/s_a1.mkv -i bt/w/s_a2.mkv -i bt/w/s_a3.mkv -i bt/w/s_b1.mkv -i bt/w/s_b2.mkv -i bt/w/s_b3.mkv \
 -ss 16.295 -t 1.62 -i bt/a/video.mov -ss 17.92 -t 1.0 -i bt/a/video.mov -ss 18.94 -t 0.56 -i bt/a/video.mov -ss 14.82 -t 3.43 -i bt/b/video.mov \
 -filter_complex "[0:v][1:v][2:v]concat=n=3:v=1[a];[3:v][4:v][5:v]concat=n=3:v=1[b];[a]pad=1080:1920:60:285:black[c];[c][b]overlay=60:865,format=yuv420p[v];[6:a]adelay=0:all=1[p];[7:a]adelay=1723:all=1[q];[8:a]afade=t=out:st=0.46:d=0.1,adelay=2873:all=1[r];[9:a]afade=t=out:st=3.33:d=0.1[s];[p][q][r][s]amix=inputs=4:normalize=0:duration=longest,volume=0.8,alimiter=limit=0.95:level=0,apad,atrim=0:6.5333[au]" \
 -map "[v]" -map "[au]" -t 6.5333 -r 60 -c:v libx264 -crf 8 -preset medium -colorspace bt709 -color_primaries bt709 -color_trc bt709 -c:a aac -b:a 256k $P/assets/footage.mp4
ffprobe -v error -show_entries stream=codec_name,nb_frames,duration -of compact $P/assets/footage.mp4
