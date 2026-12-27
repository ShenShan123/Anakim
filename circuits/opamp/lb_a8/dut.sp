* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${sink}
${prefix}2 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}3 n7 ib vss vss ${nmos} ${tail}
${prefix}4 n6 ip n7 n7 ${nmos} ${inp}
${prefix}5 out im n7 n7 ${nmos} ${inp}
${prefix}6 out n6 vdd vdd ${pmos} ${drive}
Cout out vss 'ccpf*1p'
.ends lb_a8
