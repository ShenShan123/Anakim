* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a12 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${sink}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n6 ib vss vss ${nmos} ${tail}
${prefix}4 out im n7 n7 ${nmos} ${inp}
${prefix}5 n8 ip n7 n7 ${nmos} ${inp}
${prefix}6 n7 ib vss vss ${nmos} ${tail}
${prefix}7 out n6 n9 n9 ${pmos} ${drive}
${prefix}8 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n8 n6 n10 n10 ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a12
