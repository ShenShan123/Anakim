* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a31 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${sink}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 out im n8 n8 ${nmos} ${inp}
${prefix}5 n9 n6 vss vss ${nmos} ${tail}
${prefix}6 n10 ip n8 n8 ${nmos} ${inp}
${prefix}7 n8 ib n9 n9 ${nmos} ${tail}
${prefix}8 out n10 n7 n7 ${pmos} ${drive}
${prefix}9 n10 n7 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a31
