* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a40 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${sink}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}5 out im n11 n11 ${nmos} ${inp}
${prefix}6 n9 ip n11 n11 ${nmos} ${inp}
${prefix}7 n11 ib n7 n7 ${nmos} ${tail}
${prefix}8 n6 n7 vss vss ${nmos} ${tail}
${prefix}9 out n9 n8 n8 ${pmos} ${drive}
${prefix}10 n10 n8 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a40
