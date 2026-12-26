* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2525 vb1 vb2 vb3 vb4 vin1 vout1 vref1 vss
${prefix}1 n20 n20 vss vss ${nmos} ${width}
${prefix}2 n19 n20 vss vss ${nmos} ${width}
${prefix}3 n13 n18 n11 vss ${nmos} ${width}
${prefix}4 n10 vref1 n11 vss ${nmos} ${width}
${prefix}5 n11 n8 vss vss ${nmos} ${width}
${prefix}6 n20 n10 vin1 vin1 ${pmos} ${mir}
${prefix}7 n19 n13 vin1 vin1 ${pmos} ${mir}
${prefix}8 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}9 n10 n10 vin1 vin1 ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n21 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}14 n8 n21 vin1 vin1 ${pmos} ${mir}
${prefix}15 n21 n21 vin1 vin1 ${pmos} ${mir}
R16 vin1 n9 10k
${prefix}17 n20 n9 vss vss ${nmos} ${width}
${prefix}18 n9 n9 vss vss ${nmos} ${width}
${prefix}19 n20 n20 vin1 vin1 ${pmos} ${mir}
${prefix}20 n9 n20 vin1 vin1 ${pmos} ${mir}
${prefix}21 vout1 n17 vin1 vin1 ${pmos} ${mir}
${prefix}22 n17 n16 vin1 vin1 ${pmos} ${mir}
${prefix}23 n16 n16 vin1 vin1 ${pmos} ${mir}
${prefix}24 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}25 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}26 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}27 n10 vb4 vin1 vin1 ${pmos} ${mir}
${prefix}28 n17 n10 vss vss ${nmos} ${width}
${prefix}29 n16 n19 vss vss ${nmos} ${width}
${prefix}30 n14 vb2 vss vss ${nmos} ${width}
${prefix}31 n13 vb3 n14 vss ${nmos} ${width}
${prefix}32 n15 n12 n14 vss ${nmos} ${width}
${prefix}33 n12 n19 vss vss ${nmos} ${width}
${prefix}34 n10 n10 vss vss ${nmos} ${width}
${prefix}35 n10 n19 vss vss ${nmos} ${width}
C36 vout1 n18 1p
C37 vout1 n19 1p
C38 n19 n12 1p
R39 n18 vss 10k
R40 vout1 n18 10k
.ends sky_at_2525
