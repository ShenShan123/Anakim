* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2345 ib1 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n11 n19 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n17 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n19 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n20 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n20 n20 vdd vdd ${pmos} ${mir}
R16 vdd n9 10k
${prefix}17 n19 n9 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vss vss ${nmos} ${width}
${prefix}19 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}20 n9 n19 vdd vdd ${pmos} ${mir}
R21 vout1 vss 10k
R22 n18 vss 10k
R23 n17 vss 10k
R24 vout1 n17 10k
C25 vout1 n18 1p
${prefix}26 n16 n12 vss vss ${nmos} ${width}
${prefix}27 n15 n11 ib1 ib1 ${nmos} ${width}
${prefix}28 vdd n13 n16 vss ${nmos} ${width}
${prefix}29 n12 n12 vss vss ${nmos} ${width}
${prefix}30 vin1 n16 vout1 vout1 ${nmos} ${width}
${prefix}31 vss ib1 n16 vss ${pmos} ${mir}
${prefix}32 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}33 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}34 n12 n11 n13 vdd ${pmos} ${mir}
${prefix}35 n13 vb2 vdd vdd ${pmos} ${mir}
.ends sky_at_2345
