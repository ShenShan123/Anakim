* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a5 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${drive}
${prefix}2 ib ib vdd vdd ${pmos} ${mir}
${prefix}3 out n6 n7 n7 ${nmos} ${sink}
${prefix}4 n7 n8 vss vss ${nmos} ${tail}
${prefix}5 n9 n8 vss vss ${nmos} ${tail}
${prefix}6 n8 n6 n9 n9 ${nmos} ${tail}
${prefix}7 n6 ib vdd vdd ${pmos} ${tail}
${prefix}8 out im n10 n10 ${pmos} ${inp}
${prefix}9 n8 ip n10 n10 ${pmos} ${inp}
${prefix}10 n10 ib vdd vdd ${pmos} ${tail}
Cout out vss 'ccpf*1p'
.ends lb_a5
