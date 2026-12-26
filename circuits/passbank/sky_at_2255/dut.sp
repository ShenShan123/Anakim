* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2255 vb1 vdd vin1 vout1 vref1 vss
${prefix}1 n13 n13 vss vss ${nmos} ${width}
${prefix}2 n6 n13 vss vss ${nmos} ${width}
${prefix}3 n11 vref1 n10 vss ${nmos} ${width}
${prefix}4 n9 n12 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n7 vss vss ${nmos} ${width}
${prefix}12 n14 n8 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
R16 vdd n8 10k
${prefix}17 n13 n8 vss vss ${nmos} ${width}
${prefix}18 n8 n8 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 n8 n13 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 n6 vout1 vout1 ${nmos} ${width}
R22 n9 vss 10k
R23 n12 vss 10k
R24 vout1 n12 10k
C25 vout1 n9 1p
.ends sky_at_2255
