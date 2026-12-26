* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2515 vb1 vb2 vb3 vb4 vin1 vout1 vref1 vss
${prefix}1 n21 n21 vss vss ${nmos} ${width}
${prefix}2 n20 n21 vss vss ${nmos} ${width}
${prefix}3 n14 n19 n12 vss ${nmos} ${width}
${prefix}4 n11 vref1 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n21 n11 vin1 vin1 ${pmos} ${mir}
${prefix}7 n20 n14 vin1 vin1 ${pmos} ${mir}
${prefix}8 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}9 n11 n11 vin1 vin1 ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n8 n10 vss vss ${nmos} ${width}
${prefix}16 n10 n8 vin1 vin1 ${pmos} ${mir}
R17 vin1 n10 10k
R18 vin1 n8 10k
${prefix}19 vout1 n18 vin1 vin1 ${pmos} ${mir}
${prefix}20 n18 n17 vin1 vin1 ${pmos} ${mir}
${prefix}21 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}22 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}24 n13 n14 vin1 vin1 ${pmos} ${mir}
${prefix}25 n11 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}26 n18 n11 vss vss ${nmos} ${width}
${prefix}27 n17 n20 vss vss ${nmos} ${width}
${prefix}28 n15 vb2 vss vss ${nmos} ${width}
${prefix}29 n14 vb3 n15 vss ${nmos} ${width}
${prefix}30 n16 n13 n15 vss ${nmos} ${width}
${prefix}31 n13 n20 vss vss ${nmos} ${width}
${prefix}32 n11 n11 vss vss ${nmos} ${width}
${prefix}33 n11 n20 vss vss ${nmos} ${width}
C34 vout1 n19 1p
C35 vout1 n20 1p
C36 n20 n13 1p
R37 n19 vss 10k
R38 vout1 n19 10k
.ends sky_at_2515
