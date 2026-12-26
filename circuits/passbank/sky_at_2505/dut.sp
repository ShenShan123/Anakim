* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2505 vb1 vb2 vb3 vb4 vin1 vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n19 n20 vss vss ${nmos} ${width}
${prefix}3 n13 n18 n11 vss ${nmos} ${width}
${prefix}4 n10 vref1 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n20 n10 vin1 vin1 ${pmos} ${mir}
${prefix}7 n19 n13 vin1 vin1 ${pmos} ${mir}
${prefix}8 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}9 n10 n10 vin1 vin1 ${pmos} ${mir}
${prefix}10 n8 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n9 vin1 vin1 ${pmos} ${mir}
${prefix}12 n9 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vin1 vin1 ${pmos} ${mir}
${prefix}15 vb1 n9 vin1 vin1 ${pmos} ${mir}
${prefix}16 vout1 n17 vin1 vin1 ${pmos} ${mir}
${prefix}17 n17 n16 vin1 vin1 ${pmos} ${mir}
${prefix}18 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}19 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}20 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}21 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}22 n10 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}23 n17 n10 vss vss ${nmos} ${width}
${prefix}24 n16 n19 vss vss ${nmos} ${width}
${prefix}25 n14 vb2 vss vss ${nmos} ${width}
${prefix}26 n13 vb3 n14 vss ${nmos} ${width}
${prefix}27 n15 n12 n14 vss ${nmos} ${width}
${prefix}28 n12 n19 vss vss ${nmos} ${width}
${prefix}29 n10 n10 vss vss ${nmos} ${width}
${prefix}30 n10 n19 vss vss ${nmos} ${width}
C31 vout1 n18 1p
C32 vout1 n19 1p
C33 n19 n12 1p
R34 n18 vss 10k
R35 vout1 n18 10k
.ends sky_at_2505
