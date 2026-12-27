* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_threestagea_a1_1_9 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
C1 n6 out 'ccpf*1p'
C2 n7 out 'ccpf*1p'
${prefix}3 n8 ib vdd vdd ${pmos} ${tail}
${prefix}4 n9 ib vdd vdd ${pmos} ${tail}
${prefix}5 n10 n10 vss vss ${nmos} ${tail}
${prefix}6 n6 n10 vss vss ${nmos} ${tail}
${prefix}7 n11 ib vdd vdd ${pmos} ${tail}
${prefix}8 n10 im n11 n11 ${pmos} ${inp}
${prefix}9 n6 ip n11 n11 ${pmos} ${inp}
${prefix}10 n7 n9 vss vss ${nmos} ${tail}
${prefix}11 n12 n6 vss vss ${nmos} ${tail}
${prefix}12 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 out n8 n13 n13 ${nmos} ${sink}
${prefix}15 n13 n13 vss vss ${nmos} ${tail}
${prefix}16 out n7 vdd vdd ${pmos} ${drive}
${prefix}17 n8 n8 n14 n14 ${nmos} ${tail}
${prefix}18 n14 n13 vss vss ${nmos} ${tail}
${prefix}19 n9 n9 vss vss ${nmos} ${tail}
${prefix}20 ib ib vdd vdd ${pmos} ${tail}
.ends lb_threestagea_a1_1_9
