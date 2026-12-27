* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_threestagea_a1_1_7 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
C1 n6 out 'ccpf*1p'
C2 n7 out 'ccpf*1p'
${prefix}3 n8 ib vdd vdd ${pmos} ${tail}
${prefix}4 n9 n9 vss vss ${nmos} ${tail}
${prefix}5 n6 n9 vss vss ${nmos} ${tail}
${prefix}6 n10 ib vdd vdd ${pmos} ${tail}
${prefix}7 n9 im n10 n10 ${pmos} ${inp}
${prefix}8 n6 ip n10 n10 ${pmos} ${inp}
${prefix}9 n7 n8 vss vss ${nmos} ${tail}
${prefix}10 n11 n6 vss vss ${nmos} ${tail}
${prefix}11 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 out n8 vss vss ${nmos} ${sink}
${prefix}14 out n7 vdd vdd ${pmos} ${drive}
${prefix}15 n8 n8 vss vss ${nmos} ${tail}
${prefix}16 ib ib vdd vdd ${pmos} ${tail}
.ends lb_threestagea_a1_1_7
