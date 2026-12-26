* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2486 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vin1 vout1 vref1 vss
${prefix}1 n23 n16 vss vss ${nmos} ${width}
${prefix}2 n20 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n13 n23 vss ${nmos} ${width}
${prefix}4 n28 n13 n20 vss ${nmos} ${width}
${prefix}5 n24 n27 n12 vss ${nmos} ${width}
${prefix}6 n22 vref1 n12 vss ${nmos} ${width}
${prefix}7 n12 vb2 vss vss ${nmos} ${width}
${prefix}8 n16 vb3 n22 vin1 ${pmos} ${mir}
${prefix}9 n28 vb3 n24 vin1 ${pmos} ${mir}
${prefix}10 n24 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}11 n22 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}12 n29 n13 vss vss ${nmos} ${width}
${prefix}13 n13 n13 n29 vss ${nmos} ${width}
${prefix}14 n13 n14 vin1 vin1 ${pmos} ${mir}
${prefix}15 n14 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n17 vss vss ${nmos} ${width}
${prefix}18 n17 n17 vss vss ${nmos} ${width}
${prefix}19 n14 n14 vin1 vin1 ${pmos} ${mir}
${prefix}20 vb5 n14 vin1 vin1 ${pmos} ${mir}
${prefix}21 n17 n14 vin1 vin1 ${pmos} ${mir}
${prefix}22 vout1 n26 vin1 vin1 ${pmos} ${mir}
${prefix}23 n26 n25 vin1 vin1 ${pmos} ${mir}
${prefix}24 n25 n25 vin1 vin1 ${pmos} ${mir}
${prefix}25 n22 n22 vin1 vin1 ${pmos} ${mir}
${prefix}26 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}27 n18 n19 vin1 vin1 ${pmos} ${mir}
${prefix}28 n15 vb6 vin1 vin1 ${pmos} ${mir}
${prefix}29 n26 n15 vss vss ${nmos} ${width}
${prefix}30 n25 n28 vss vss ${nmos} ${width}
${prefix}31 n21 vb7 vss vss ${nmos} ${width}
${prefix}32 n19 vb8 n21 vss ${nmos} ${width}
${prefix}33 n22 n18 n21 vss ${nmos} ${width}
${prefix}34 n18 n28 vss vss ${nmos} ${width}
${prefix}35 n15 n15 vss vss ${nmos} ${width}
${prefix}36 n15 n28 vss vss ${nmos} ${width}
C37 vout1 n27 1p
C38 vout1 n28 1p
C39 n28 n18 1p
R40 n27 vss 10k
R41 vout1 n27 10k
.ends sky_at_2486
