param([string]$In, [string]$Out, [string]$Fill1 = '96,165,250', [string]$Fill2 = '59,130,246', [string]$Ink = '10,18,45', [int]$GroundY = 161)
Add-Type -AssemblyName System.Drawing
$src = @"
using System; using System.Drawing; using System.Drawing.Imaging; using System.Collections.Generic;
public static class Recolor {
  static double Cl(double v){ return v<0?0:(v>1?1:v); }
  public static void Run(string inP, string outP, int[] f1, int[] f2, int[] ink, int groundY){
    Bitmap s=new Bitmap(inP); int w=s.Width, h=s.Height;
    double[,] A=new double[w,h], B=new double[w,h], O=new double[w,h];
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){ Color c=s.GetPixel(x,y);
      double a=Cl((c.R-c.B)/211.0), b=Cl(1-c.R/255.0);            /* a = 노랑 양 · b = 검정 양 · 나머지 = 흰색 */
      if(a+b>1){ double t=a+b; a/=t; b/=t; }
      A[x,y]=a; B[x,y]=b; O[x,y]=Cl((179-c.G)/18.0);               /* 짙은 주황(#FFA120) 쪽일수록 1 */
    }
    /* 바탕 노랑 = 가장자리에서 이어진 노랑 */
    bool[,] bg=new bool[w,h]; Stack<int> st=new Stack<int>();
    Func<int,int,bool> isY=(x,y)=> A[x,y]>0.6 && B[x,y]<0.25 && O[x,y]<0.75;
    for(int x=0;x<w;x++){ st.Push(x); st.Push(0); st.Push(x); st.Push(h-1); }
    for(int y=0;y<h;y++){ st.Push(0); st.Push(y); st.Push(w-1); st.Push(y); }
    while(st.Count>0){ int y=st.Pop(), x=st.Pop(); if(x<0||y<0||x>=w||y>=h||bg[x,y]||!isY(x,y)) continue; bg[x,y]=true;
      st.Push(x+1); st.Push(y); st.Push(x-1); st.Push(y); st.Push(x); st.Push(y+1); st.Push(x); st.Push(y-1); }
    Bitmap o=new Bitmap(w,h,PixelFormat.Format32bppArgb);
    for(int y=0;y<h;y++) for(int x=0;x<w;x++){
      double a=A[x,y], b=B[x,y], c=Math.Max(0,1-a-b), t=O[x,y];
      bool nb=false; for(int dy=-1;dy<=1&&!nb;dy++) for(int dx=-1;dx<=1;dx++){ int xx=x+dx, yy=y+dy; if(xx>=0&&yy>=0&&xx<w&&yy<h&&bg[xx,yy]){ nb=true; break; } }
      if(nb){ double al=Cl(1-a), d=b+c, r=255, g=255, bl=255;
        if(al>0.02 && d>0){ r=(b*ink[0]+c*255)/d; g=(b*ink[1]+c*255)/d; bl=(b*ink[2]+c*255)/d; } else al=0;
        /* 바닥 (2026-12-08) — 원본은 노란 바탕이 곧 바닥이었다. 건물 밑선(groundY)부터 아래를 짙은 남색 띠로 깔고, 원본의 바닥 점무늬는 옅은 흰 점으로 */
        if(y>=groundY){
          if(a>0.9 && b<0.05 && t>0.15 && al<=0.02){ al=Cl(t)*0.45; r=255; g=255; bl=255; }
          double gA=0.20+0.16*(y-groundY)/(double)Math.Max(1,h-1-groundY), oA=al+gA*(1-al);
          r=(r*al+ink[0]*gA*(1-al))/oA; g=(g*al+ink[1]*gA*(1-al))/oA; bl=(bl*al+ink[2]*gA*(1-al))/oA; al=oA;
          if(y==groundY){ r=255; g=255; bl=255; al=Math.Max(al,0.30); }   /* 바닥선 */
        }
        if(al<=0.02){ o.SetPixel(x,y,Color.FromArgb(0,0,0,0)); continue; }
        o.SetPixel(x,y,Color.FromArgb((int)(Cl(al)*255),(int)r,(int)g,(int)bl)); }
      else { double fr=f1[0]+(f2[0]-f1[0])*t, fg=f1[1]+(f2[1]-f1[1])*t, fb=f1[2]+(f2[2]-f1[2])*t;
        o.SetPixel(x,y,Color.FromArgb(255,(int)(a*fr+b*ink[0]+c*255),(int)(a*fg+b*ink[1]+c*255),(int)(a*fb+b*ink[2]+c*255))); }
    }
    o.Save(outP, ImageFormat.Png); s.Dispose(); o.Dispose();
  }
}
"@
Add-Type -TypeDefinition $src -ReferencedAssemblies System.Drawing.Common,System.Drawing.Primitives,System.Collections,System.Runtime,System.Private.CoreLib
[Recolor]::Run($In, $Out, [int[]]($Fill1 -split ','), [int[]]($Fill2 -split ','), [int[]]($Ink -split ','), $GroundY)
"saved $Out"


