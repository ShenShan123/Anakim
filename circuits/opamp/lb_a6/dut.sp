* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a6 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${drive}
${prefix}2 n8 n8 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${mir}
${prefix}4 out n6 n8 n8 ${nmos} ${sink}
${prefix}5 n7 n8 vss vss ${nmos} ${tail}
${prefix}6 out im n9 n9 ${pmos} ${inp}
${prefix}7 n6 ip n9 n9 ${pmos} ${inp}
${prefix}8 n9 ib vdd vdd ${pmos} ${tail}
Cout out vss 'ccpf*1p'
.ends lb_a6
