* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2508 vb1 vb2 vb3 vin1 vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n19 n20 vss vss ${nmos} ${width}
${prefix}3 n12 n17 n10 vss ${nmos} ${width}
${prefix}4 n9 vref1 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n20 n9 vin1 vin1 ${pmos} ${mir}
${prefix}7 n19 n12 vin1 vin1 ${pmos} ${mir}
${prefix}8 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}9 n9 n9 vin1 vin1 ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vin1 vin1 ${pmos} ${mir}
R12 vin1 n18 10k
R13 n8 vss 10k
${prefix}14 n8 n8 n18 vin1 ${pmos} ${mir}
${prefix}15 vout1 n16 vin1 vin1 ${pmos} ${mir}
${prefix}16 n16 n15 vin1 vin1 ${pmos} ${mir}
${prefix}17 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}18 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}19 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}20 n11 n12 vin1 vin1 ${pmos} ${mir}
${prefix}21 n9 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}22 n16 n9 vss vss ${nmos} ${width}
${prefix}23 n15 n19 vss vss ${nmos} ${width}
${prefix}24 n13 vb2 vss vss ${nmos} ${width}
${prefix}25 n12 vb3 n13 vss ${nmos} ${width}
${prefix}26 n14 n11 n13 vss ${nmos} ${width}
${prefix}27 n11 n19 vss vss ${nmos} ${width}
${prefix}28 n9 n9 vss vss ${nmos} ${width}
${prefix}29 n9 n19 vss vss ${nmos} ${width}
C30 vout1 n17 1p
C31 vout1 n19 1p
C32 n19 n11 1p
R33 n17 vss 10k
R34 vout1 n17 10k
.ends sky_at_2508
