* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2511 vb1 vb2 vb3 vb4 vin1 vout1 vref1 vss
${prefix}1 n24 n24 vss vss ${nmos} ${width}
${prefix}2 n23 n24 vss vss ${nmos} ${width}
${prefix}3 n17 n22 n15 vss ${nmos} ${width}
${prefix}4 n14 vref1 n15 vss ${nmos} ${width}
${prefix}5 n15 n12 vss vss ${nmos} ${width}
${prefix}6 n24 n14 vin1 vin1 ${pmos} ${mir}
${prefix}7 n23 n17 vin1 vin1 ${pmos} ${mir}
${prefix}8 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}9 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}12 n9 n10 vb1 vss ${nmos} ${width}
${prefix}13 n11 n8 n9 vss ${nmos} ${width}
${prefix}14 n10 n10 n9 vss ${nmos} ${width}
${prefix}15 n8 n8 n11 vss ${nmos} ${width}
${prefix}16 vb1 vb1 vss vss ${nmos} ${width}
${prefix}17 n13 n11 vss vss ${nmos} ${width}
${prefix}18 n10 n13 vin1 vin1 ${pmos} ${mir}
${prefix}19 n8 n13 vin1 vin1 ${pmos} ${mir}
${prefix}20 vb1 n13 vin1 vin1 ${pmos} ${mir}
${prefix}21 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}22 vout1 n21 vin1 vin1 ${pmos} ${mir}
${prefix}23 n21 n20 vin1 vin1 ${pmos} ${mir}
${prefix}24 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}25 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}26 n17 n17 vin1 vin1 ${pmos} ${mir}
${prefix}27 n16 n17 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}29 n21 n14 vss vss ${nmos} ${width}
${prefix}30 n20 n23 vss vss ${nmos} ${width}
${prefix}31 n18 vb2 vss vss ${nmos} ${width}
${prefix}32 n17 vb3 n18 vss ${nmos} ${width}
${prefix}33 n19 n16 n18 vss ${nmos} ${width}
${prefix}34 n16 n23 vss vss ${nmos} ${width}
${prefix}35 n14 n14 vss vss ${nmos} ${width}
${prefix}36 n14 n23 vss vss ${nmos} ${width}
C37 vout1 n22 1p
C38 vout1 n23 1p
C39 n23 n16 1p
R40 n22 vss 10k
R41 vout1 n22 10k
.ends sky_at_2511
