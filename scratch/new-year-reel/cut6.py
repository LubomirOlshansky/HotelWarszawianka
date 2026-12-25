"""cut6.py OUT [W:H]: the 10-second cut. EDL: folder, first second in the take, length."""
import subprocess,sys
EDL=[("C_chase",1.5,2.5),("B_clock",.5,1.5),("B_mirror",.1,1.0),("B_party",.9,1.0),("C_front",.5,1.5),("B_finale",1.0,2.5)]
if __name__=="__main__":
    L=[]
    for d,a,n in EDL:
        for k in range(round(n*30)): L.append("file '/tmp/ny/%s/f%08d.png'\nduration 0.0333333\n"%(d,63+round(a*30)+k))
    print(len(L)); open("list6.txt","w").write("".join(L))
    subprocess.run(["ffmpeg","-v","error","-y","-f","concat","-safe","0","-i","list6.txt","-i","snd6.wav","-vf","fps=30,scale=%s:flags=lanczos,format=yuv420p"%(sys.argv[2] if len(sys.argv)>2 else "1080:1920"),"-c:v","libx264","-crf","20","-preset","medium","-c:a","aac","-b:a","256k","-frames:v",str(len(L)),"-t","10","-movflags","+faststart",sys.argv[1]],check=True)
