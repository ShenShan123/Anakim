* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a32 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${sink}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 out im n9 n9 ${nmos} ${inp}
${prefix}5 n10 ip n9 n9 ${nmos} ${inp}
${prefix}6 n9 ib n7 n7 ${nmos} ${tail}
${prefix}7 n6 n7 vss vss ${nmos} ${tail}
${prefix}8 out n10 n8 n8 ${pmos} ${drive}
${prefix}9 n10 n8 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a32
