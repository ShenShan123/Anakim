* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_telescopic_amp ip im out bias vdd vss
Ecm cm vss vdd vss 0.65
${prefix}3 n0 n0 vss vss ${nmos} ${tail}
G4 n1 vss cur='v(bias,vss)*20u/vd'
G5 vdd n0 cur='v(bias,vss)*20u/vd'
${prefix}6 n1 n1 vdd vdd ${pmos} ${mir}
${prefix}7 n2 n2 n3 vss ${nmos} ${tail}
${prefix}8 n4 n4 n5 vss ${nmos} ${tail}
${prefix}9 n5 n5 vss vss ${nmos} ${tail}
${prefix}10 n6 n3 vss vss ${nmos} ${tail}
${prefix}11 n7 n3 vss vss ${nmos} ${tail}
${prefix}12 n8 n3 vss vss ${nmos} ${tail}
${prefix}13 n9 n5 n6 vss ${nmos} ${tail}
${prefix}14 n10 n5 n7 vss ${nmos} ${tail}
${prefix}15 n3 n5 n8 vss ${nmos} ${tail}
${prefix}16 n9 n10 n11 vdd ${pmos} ${mir}
${prefix}17 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n4 n1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n2 n1 vdd vdd ${pmos} ${mir}
${prefix}21 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}22 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}23 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n13 n10 n12 vdd ${pmos} ${mir}
${prefix}25 out n10 n14 vdd ${pmos} ${drive}
${prefix}26 n16 n10 n15 vdd ${pmos} ${mir}
${prefix}27 n16 n16 n17 vss ${nmos} ${tail}
${prefix}28 n17 cm n18 vss ${nmos} ${tail}
${prefix}29 n19 n5 n20 vss ${nmos} ${tail}
${prefix}30 n20 n3 vss vss ${nmos} ${tail}
${prefix}31 n18 n5 n21 vss ${nmos} ${tail}
${prefix}32 n22 im n19 vss ${nmos} ${inp}
${prefix}33 n23 n3 vss vss ${nmos} ${tail}
${prefix}34 n24 ip n19 vss ${nmos} ${inp}
${prefix}35 n19 n5 n23 vss ${nmos} ${tail}
${prefix}36 out n16 n22 vss ${nmos} ${sink}
${prefix}37 n13 n16 n24 vss ${nmos} ${tail}
${prefix}38 n21 n3 vss vss ${nmos} ${tail}
Cout out vss 'ccpf*1p'
.ends ampic_telescopic_amp
