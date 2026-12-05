#!/usr/bin/env bash
# OS Resource Management and Virtual Memory Simulator
# Run: bash os_simulator.sh

pause(){ echo; read -r -p "Press Enter to return to menu..." _; }
read_num(){
  local v
  while true; do
    read -r -p "$1" v
    if [[ "$v" =~ ^[0-9]+$ ]]; then REPLY="$v"; return; fi
    echo "Enter a non-negative integer."
  done
}
bankers(){
 echo "=== Banker's Algorithm ==="
 read_num "Processes: "; n=$REPLY
 read_num "Resource types: "; m=$REPLY
 ((n>0 && m>0)) || { echo "Values must be positive."; return; }
 declare -a total alloc mx need avail finish seq
 for ((j=0;j<m;j++)); do read_num "Total R$j: "; total[j]=$REPLY; done
 echo "Allocation matrix:"
 for ((i=0;i<n;i++)); do for ((j=0;j<m;j++)); do read_num "P$i R$j: "; alloc[$((i*m+j))]=$REPLY; done; done
 echo "Maximum matrix:"
 for ((i=0;i<n;i++)); do for ((j=0;j<m;j++)); do
   read_num "P$i R$j: "; mx[$((i*m+j))]=$REPLY
   (( mx[$((i*m+j))] >= alloc[$((i*m+j))] )) || { echo "Maximum cannot be below allocation."; return; }
   need[$((i*m+j))]=$((mx[$((i*m+j))]-alloc[$((i*m+j))]))
 done; done
 for ((j=0;j<m;j++)); do
   sum=0; for ((i=0;i<n;i++)); do sum=$((sum+alloc[$((i*m+j))])); done
   ((sum<=total[j])) || { echo "Allocation exceeds total."; return; }
   avail[j]=$((total[j]-sum))
 done
 echo "Need matrix:"
 for ((i=0;i<n;i++)); do printf "P$i: "; for ((j=0;j<m;j++)); do printf "%s " "${need[$((i*m+j))]}"; done; echo; done
 for ((i=0;i<n;i++)); do finish[i]=0; done
 count=0
 while ((count<n)); do
   progress=0
   for ((i=0;i<n;i++)); do if ((finish[i]==0)); then
     can=1; for ((j=0;j<m;j++)); do ((need[$((i*m+j))]<=avail[j])) || can=0; done
     if ((can)); then for ((j=0;j<m;j++)); do avail[j]=$((avail[j]+alloc[$((i*m+j))])); done
       finish[i]=1; seq[count]=$i; count=$((count+1)); progress=1
     fi
   fi; done
   ((progress)) || break
 done
 if ((count==n)); then printf "SAFE sequence: "; printf "P%s " "${seq[@]}"; echo
 else echo "UNSAFE state: no safe sequence found."; fi
 unset total alloc mx need avail finish seq
}
pages(){
 mode="$1"; echo "=== $mode Page Replacement ==="
 read_num "Number of page references: "; n=$REPLY
 ((n>0)) || { echo "Must be positive."; return; }
 declare -a pg fr used
 for ((i=0;i<n;i++)); do read_num "Page $((i+1)): "; pg[i]=$REPLY; done
 read_num "Number of frames: "; f=$REPLY
 ((f>0)) || { echo "Frames must be positive."; return; }
 for ((j=0;j<f;j++)); do fr[j]=-1; used[j]=-1; done
 hits=0; faults=0
 for ((i=0;i<n;i++)); do
   hit=0; pos=-1
   for ((j=0;j<f;j++)); do if ((fr[j]==pg[i])); then hit=1; pos=$j; break; fi; done
   if ((hit)); then hits=$((hits+1)); used[pos]=$i
   else
     faults=$((faults+1)); for ((j=0;j<f;j++)); do if ((fr[j]==-1)); then pos=$j; break; fi; done
     if ((pos==-1)); then
       if [[ "$mode" == FIFO ]]; then pos=$(((faults-1)%f))
       elif [[ "$mode" == LRU ]]; then
         pos=0; oldest=${used[0]}
         for ((j=1;j<f;j++)); do if ((used[j]<oldest)); then oldest=${used[j]}; pos=$j; fi; done
       else
         far=-1; pos=0
         for ((j=0;j<f;j++)); do next=$((n+1))
           for ((k=i+1;k<n;k++)); do if ((pg[k]==fr[j])); then next=$k; break; fi; done
           if ((next>far)); then far=$next; pos=$j; fi
         done
       fi
     fi
     fr[pos]=${pg[i]}; used[pos]=$i
   fi
   printf "%s | " "${pg[i]}"; for ((j=0;j<f;j++)); do if ((fr[j]<0)); then printf -- "- "; else printf "%s " "${fr[j]}"; fi; done
   ((hit)) && echo "| HIT" || echo "| FAULT"
 done
 echo "Hits: $hits  Faults: $faults"
 awk -v h="$hits" -v f="$faults" -v n="$n" 'BEGIN{printf "Hit ratio: %.2f%% | Fault ratio: %.2f%%\n",100*h/n,100*f/n}'
 unset pg fr used
}
memory(){
 mode="$1"; echo "=== $mode Memory Allocation ==="
 read_num "Number of blocks: "; b=$REPLY
 read_num "Number of processes: "; p=$REPLY
 ((b>0 && p>0)) || { echo "Counts must be positive."; return; }
 declare -a block proc result
 for ((i=0;i<b;i++)); do read_num "Block $((i+1)) size: "; block[i]=$REPLY; done
 for ((i=0;i<p;i++)); do read_num "Process $((i+1)) size: "; proc[i]=$REPLY; result[i]=-1; done
 for ((i=0;i<p;i++)); do choice=-1
   for ((j=0;j<b;j++)); do if ((block[j]>=proc[i])); then
     if [[ "$mode" == "First Fit" ]]; then choice=$j; break
     elif [[ "$mode" == "Best Fit" ]]; then ((choice<0 || block[j]<block[choice])) && choice=$j
     else ((choice<0 || block[j]>block[choice])) && choice=$j; fi
   fi; done
   if ((choice>=0)); then result[i]=$((choice+1)); block[choice]=$((block[choice]-proc[i])); fi
 done
 printf "%-10s %-14s %s\n" Process Size Block
 for ((i=0;i<p;i++)); do
   if ((result[i]<0)); then printf "%-10s %-14s %s\n" "P$((i+1))" "${proc[i]}" "Not allocated"
   else printf "%-10s %-14s %s\n" "P$((i+1))" "${proc[i]}" "${result[i]}"; fi
 done
 unset block proc result
}
while true; do
 clear 2>/dev/null || true
 echo "=========================================="
 echo " OS RESOURCE & VIRTUAL MEMORY SIMULATOR"
 echo "             BASH SHELL"
 echo "=========================================="
 echo "1. Banker's Algorithm"
 echo "2. FIFO Page Replacement"
 echo "3. LRU Page Replacement"
 echo "4. Optimal Page Replacement"
 echo "5. First Fit Memory Allocation"
 echo "6. Best Fit Memory Allocation"
 echo "7. Worst Fit Memory Allocation"
 echo "8. About"
 echo "0. Exit"
 read -r -p "Choose: " ch
 case "$ch" in
  1) bankers; pause;; 2) pages FIFO; pause;; 3) pages LRU; pause;;
  4) pages Optimal; pause;; 5) memory "First Fit"; pause;;
  6) memory "Best Fit"; pause;; 7) memory "Worst Fit"; pause;;
  8) echo "Bash-based educational simulator for OS algorithms."; pause;;
  0) echo "Goodbye."; exit 0;;
  *) echo "Invalid choice."; pause;;
 esac
done
