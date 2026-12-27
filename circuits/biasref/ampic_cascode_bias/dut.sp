* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_cascode_bias vdd vout1 vss
${prefix}2 n0 n0 vss vss ${nmos} ${width}
G3 n1 vss cur='v(vdd,vss)*vb*20u/vd'
G4 vdd n0 cur='v(vdd,vss)*vb*20u/vd'
${prefix}5 n1 n1 vdd vdd ${pmos} ${mir}
${prefix}6 n2 n2 vout1 vss ${nmos} ${width}
${prefix}7 n3 n3 n4 vss ${nmos} ${width}
${prefix}8 n4 n4 vss vss ${nmos} ${width}
${prefix}9 n5 vout1 vss vss ${nmos} ${width}
${prefix}10 n6 vout1 vss vss ${nmos} ${width}
${prefix}11 n7 vout1 vss vss ${nmos} ${width}
${prefix}12 n8 n4 n5 vss ${nmos} ${width}
${prefix}13 n9 n4 n6 vss ${nmos} ${width}
${prefix}14 vout1 n4 n7 vss ${nmos} ${width}
${prefix}15 n8 n9 n10 vdd ${pmos} ${mir}
${prefix}16 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}17 n3 n1 vdd vdd ${pmos} ${mir}
${prefix}18 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}19 n2 n1 vdd vdd ${pmos} ${mir}
.ends ampic_cascode_bias
