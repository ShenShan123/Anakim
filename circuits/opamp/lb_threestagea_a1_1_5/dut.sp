* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_threestagea_a1_1_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
C1 n6 out 'ccpf*1p'
C2 n7 out 'ccpf*1p'
${prefix}3 n8 ib vss vss ${nmos} ${tail}
${prefix}4 n9 ib vss vss ${nmos} ${tail}
${prefix}5 n10 n10 vss vss ${nmos} ${tail}
${prefix}6 n6 n10 vss vss ${nmos} ${tail}
${prefix}7 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}8 n10 im n11 n11 ${pmos} ${inp}
${prefix}9 n6 ip n11 n11 ${pmos} ${inp}
${prefix}10 n7 ib vss vss ${nmos} ${tail}
${prefix}11 n12 n6 vss vss ${nmos} ${tail}
${prefix}12 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}14 out n7 vss vss ${nmos} ${sink}
${prefix}15 out n8 n13 n13 ${pmos} ${drive}
${prefix}16 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}17 ib ib vss vss ${nmos} ${tail}
${prefix}18 n8 n8 n14 n14 ${pmos} ${mir}
${prefix}19 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}20 n9 n9 vdd vdd ${pmos} ${mir}
.ends lb_threestagea_a1_1_5
