* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2507 vb1 vb2 vb3 vin1 vout1 vref1 vss
${prefix}1 n19 n19 vss vss ${nmos} ${width}
${prefix}2 n18 n19 vss vss ${nmos} ${width}
${prefix}3 n12 n17 n10 vss ${nmos} ${width}
${prefix}4 n9 vref1 n10 vss ${nmos} ${width}
${prefix}5 n10 n7 vss vss ${nmos} ${width}
${prefix}6 n19 n9 vin1 vin1 ${pmos} ${mir}
${prefix}7 n18 n12 vin1 vin1 ${pmos} ${mir}
${prefix}8 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}9 n9 n9 vin1 vin1 ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vin1 vin1 ${pmos} ${mir}
R12 n8 vss 10k
${prefix}13 n8 n8 vin1 vin1 ${pmos} ${mir}
${prefix}14 vout1 n16 vin1 vin1 ${pmos} ${mir}
${prefix}15 n16 n15 vin1 vin1 ${pmos} ${mir}
${prefix}16 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}17 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}18 n12 n12 vin1 vin1 ${pmos} ${mir}
${prefix}19 n11 n12 vin1 vin1 ${pmos} ${mir}
${prefix}20 n9 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}21 n16 n9 vss vss ${nmos} ${width}
${prefix}22 n15 n18 vss vss ${nmos} ${width}
${prefix}23 n13 vb2 vss vss ${nmos} ${width}
${prefix}24 n12 vb3 n13 vss ${nmos} ${width}
${prefix}25 n14 n11 n13 vss ${nmos} ${width}
${prefix}26 n11 n18 vss vss ${nmos} ${width}
${prefix}27 n9 n9 vss vss ${nmos} ${width}
${prefix}28 n9 n18 vss vss ${nmos} ${width}
C29 vout1 n17 1p
C30 vout1 n18 1p
C31 n18 n11 1p
R32 n17 vss 10k
R33 vout1 n17 10k
.ends sky_at_2507
