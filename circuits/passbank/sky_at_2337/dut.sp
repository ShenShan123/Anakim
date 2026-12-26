* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2337 ib1 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n13 n21 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n14 vss ${nmos} ${width}
${prefix}4 n12 n19 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n21 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 vb2 n11 vss vss ${nmos} ${width}
${prefix}15 n9 n11 vss vss ${nmos} ${width}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb2 vdd vdd ${pmos} ${mir}
R18 n11 n9 10k
R19 vout1 vss 10k
R20 n20 vss 10k
R21 n19 vss 10k
R22 vout1 n19 10k
C23 vout1 n20 1p
${prefix}24 n18 n14 vss vss ${nmos} ${width}
${prefix}25 n17 n13 ib1 ib1 ${nmos} ${width}
${prefix}26 vdd n15 n18 vss ${nmos} ${width}
${prefix}27 n14 n14 vss vss ${nmos} ${width}
${prefix}28 vin1 n18 vout1 vout1 ${nmos} ${width}
${prefix}29 vss ib1 n18 vss ${pmos} ${mir}
${prefix}30 n18 n17 vdd vdd ${pmos} ${mir}
${prefix}31 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}32 n14 n13 n15 vdd ${pmos} ${mir}
${prefix}33 n15 vb3 vdd vdd ${pmos} ${mir}
.ends sky_at_2337
