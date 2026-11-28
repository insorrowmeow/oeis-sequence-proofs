// Compile with a C# compiler. See Search.md for the certificate algorithm.
using System;
using System.IO;
using System.Collections.Generic;

class CentroidSearch {
    class Branch {
        public int[] children;
        public int size, sideMask;
        public bool hasFour;
        public int[] cuts, gain;
    }
    static List<Branch> branches = new List<Branch>();
    static List<int>[] sizes;
    static int n, first, last, half, target, degree;
    static int[] selected = new int[4], parts = new int[4];
    static bool makingBranches;
    static long all, four, splitPass, shapePass;
    static StreamWriter candidates;

    static void AddBranch(int size, int count) {
        var b = new Branch { size = size, children = new int[count],
            hasFour = count == 3, sideMask = 1 << size };
        Array.Copy(selected,b.children,count);
        foreach (int j in b.children) {
            b.sideMask |= branches[j].sideMask;
            b.hasFour |= branches[j].hasFour;
        }
        sizes[size].Add(branches.Count); branches.Add(b);
    }
    static int CompareToHalf(int count, int id) {
        var other = branches[id].children;
        if (count != other.Length) return count.CompareTo(other.Length);
        for (int i=0; i<count; i++) {
            int d=selected[i].CompareTo(other[i]); if (d!=0) return d;
        }
        return 0;
    }
    static void PrintBranch(int j) {
        candidates.Write('(');
        foreach(int child in branches[j].children) PrintBranch(child);
        candidates.Write(')');
    }
    static void Test(int count) {
        int end=selected[count-1];
        // For a balanced edge use only the lexicographically first orientation.
        if (2*branches[end].size == n && CompareToHalf(count-1,end)>0) return;
        all++;
        bool deg4=count==4; int mask=0;
        for(int i=0;i<count;i++){
            Branch b=branches[selected[i]]; deg4|=b.hasFour; mask|=b.sideMask;
        }
        if(!deg4) return;
        four++;
        if(mask!=target) return;
        splitPass++;
        for(int q=2;q<=half;q++) {
            int baseline=0,best=0;
            for(int i=0;i<count;i++) {
                Branch b=branches[selected[i]];
                baseline+=b.cuts[q]; best=Math.Max(best,b.gain[q]);
            }
            if(baseline+best < (n-1)/q) return;
        }
        shapePass++;
        candidates.Write('('); for(int i=0;i<count;i++) PrintBranch(selected[i]);
        candidates.WriteLine(')');
    }
    static void ChooseIds(int pos) {
        if(pos==degree) {
            if(makingBranches) AddBranch(n,degree); else Test(degree);
            return;
        }
        var group=sizes[parts[pos]];
        int start=(pos>0 && parts[pos-1]==parts[pos]) ? selected[pos-1] : group[0];
        for(int j=start; j<=group[group.Count-1]; j++) {
            selected[pos]=j; ChooseIds(pos+1);
        }
    }
    static void ChooseSizes(int pos,int remaining,int minimum,int maximum) {
        if(pos==degree) { if(remaining==0) ChooseIds(0); return; }
        int left=degree-pos-1;
        int low=Math.Max(minimum,remaining-left*maximum);
        int high=Math.Min(maximum,remaining/(left+1));
        for(int s=low;s<=high;s++) {
            parts[pos]=s; ChooseSizes(pos+1,remaining-s,s,maximum);
        }
    }
    static void SetupModuli() {
        foreach(Branch b in branches) {
            if(b.size>n-half) break;
            b.cuts=new int[half+1]; b.gain=new int[half+1];
            for(int q=2;q<=half;q++) {
                int own=b.size%q==0?1:0, best=0;
                b.cuts[q]=own;
                foreach(int child in b.children) {
                    b.cuts[q]+=branches[child].cuts[q];
                    best=Math.Max(best,branches[child].gain[q]);
                }
                b.gain[q]=best+((n-b.size)%q==0?1:0)-own;
            }
        }
    }
    static long Multisets(int classes,int k) {
        long r=1;
        for (int j=0;j<k;j++) r=checked(r*(classes+j))/(j+1);
        return r;
    }
    static long CountCentroids(bool allowFour) {
        // Count the multisets of branches by ordinary generating functions.
        long[,] dp=new long[5,n]; dp[0,0]=1;
        int deg=allowFour?4:3;
        for (int s=1;s<=half;s++) {
            int many=0;
            foreach(int id in sizes[s]) if(allowFour || !branches[id].hasFour)many++;
            for(int d=deg;d>=1;d--) for(int w=n-1;w>=s;w--)
                for(int k=1;k<=d && k*s<=w;k++)
                    dp[d,w]=checked(dp[d,w]+Multisets(many,k)*dp[d-k,w-k*s]);
        }
        long result=0; for(int d=2;d<=deg;d++) result+=dp[d,n-1];
        if(n%2==0){
            int r=0; foreach(int id in sizes[half]) if(allowFour || !branches[id].hasFour)r++;
            result-=(long)r*(r-1)/2;
        }
        return result;
    }
    static void JoinHalves() {
        // Any tree passing the bipartition test splits along an edge into
        // rooted trees of orders floor(n/2) and ceil(n/2). Group larger sides by
        // contained sizes of pendent subtrees and join only complementary masks.
        var bins=new Dictionary<int,List<int>>();
        foreach(int bid in sizes[n-half]){
            int mask=branches[bid].sideMask & target;
            if(!bins.ContainsKey(mask)) bins[mask]=new List<int>();
            bins[mask].Add(bid);
        }
        var compatible=new Dictionary<int,List<List<int>>>();
        var left=sizes[half];
        foreach(int aid in left) {
            var a=branches[aid]; int amask=a.sideMask;
            if(!compatible.ContainsKey(amask)){
                var options=new List<List<int>>();
                foreach(var bin in bins) if((bin.Key|amask)==target) options.Add(bin.Value);
                compatible[amask]=options;
            }
            foreach(var group in compatible[amask]) foreach(int bid in group) {
                var b=branches[bid];
                if(!a.hasFour && !b.hasFour) continue;
                if(n%2==0 && aid>bid) continue;
                if(n%2==1 && b.children.Length==1 && aid>b.children[0])continue;
                splitPass++;
                bool ok=true;
                for(int q=2;q<=half;q++){
                    int big=(n-half)%q==0?1:0,small=half%q==0?1:0;
                    int best=Math.Max(a.gain[q],b.gain[q]-small+big);
                    if(a.cuts[q]+b.cuts[q]-big+Math.Max(0,best)<(n-1)/q){
                        ok=false;break;
                    }
                }
                if(!ok)continue;
                shapePass++; candidates.Write('(');
                // Match the canonical size-then-id ordering of the other generator.
                var kids=new List<int>(b.children);kids.Add(aid);kids.Sort();
                foreach(int j in kids)PrintBranch(j);
                candidates.WriteLine(')');
            }
        }
    }
    static void Main(string[] args) {
        if (args.Length!=4 && (args.Length!=5 || args[4]!="--halves")) throw new ArgumentException("first last candidates.txt counts.txt [--halves]");
        bool halves=args.Length==5;
        first=int.Parse(args[0]);last=int.Parse(args[1]);
        if(first<3 || first>last || last>45) throw new ArgumentException("3 <= first <= last <= 45");
        sizes=new List<int>[(last+1)/2+1];
        for(int i=0;i<sizes.Length;i++) sizes[i]=new List<int>();
        makingBranches=true; AddBranch(1,0);
        for(n=2;n<sizes.Length;n++)
            for(degree=1;degree<=Math.Min(3,n-1);degree++) ChooseSizes(0,n-1,1,n-1);
        makingBranches=false;
        using(candidates=new StreamWriter(args[2]))
        using(var counts=new StreamWriter(args[3])) {
            counts.WriteLine("order maxDegreeAtMostFour maxDegreeFour bipartitionsPass modularPartitionsPass");
            for(n=first;n<=last;n++) {
                half=n/2; target=(1<<(half+1))-2; SetupModuli();
                all=four=splitPass=shapePass=0;
                if(halves) {
                    all=CountCentroids(true);four=all-CountCentroids(false);JoinHalves();
                } else {
                    for(degree=2;degree<=Math.Min(4,n-1);degree++) ChooseSizes(0,n-1,1,half);
                }
                string row=String.Join(" ",n,all,four,splitPass,shapePass);
                counts.WriteLine(row); counts.Flush(); candidates.Flush();
                Console.WriteLine(row);
            }
        }
    }
}
