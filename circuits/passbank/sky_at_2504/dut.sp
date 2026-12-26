* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2504 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vb8 vin1 vout1 vref1 vss
${prefix}1 n24 vref1 n15 n20 ${pmos} ${mir}
${prefix}2 n25 n28 n15 n20 ${pmos} ${mir}
${prefix}3 n15 vb1 vin1 vin1 ${pmos} ${mir}
${prefix}4 n17 vb3 n22 vin1 ${pmos} ${mir}
${prefix}5 n29 vb3 n21 vin1 ${pmos} ${mir}
${prefix}6 n22 n17 vin1 vin1 ${pmos} ${mir}
${prefix}7 n21 n17 vin1 vin1 ${pmos} ${mir}
${prefix}8 n25 vb2 vss vss ${nmos} ${width}
${prefix}9 n24 vb2 vss vss ${nmos} ${width}
${prefix}10 n17 n12 n25 vss ${nmos} ${width}
${prefix}11 n29 n12 n24 vss ${nmos} ${width}
${prefix}12 n30 n12 vss vss ${nmos} ${width}
${prefix}13 n12 n12 n30 vss ${nmos} ${width}
${prefix}14 n12 n13 vin1 vin1 ${pmos} ${mir}
${prefix}15 n13 vb5 vb4 vss ${nmos} ${width}
${prefix}16 vb5 vb4 vss vss ${nmos} ${width}
${prefix}17 vb4 n16 vss vss ${nmos} ${width}
${prefix}18 n16 n16 vss vss ${nmos} ${width}
${prefix}19 n13 n13 vin1 vin1 ${pmos} ${mir}
${prefix}20 vb5 n13 vin1 vin1 ${pmos} ${mir}
${prefix}21 n16 n13 vin1 vin1 ${pmos} ${mir}
${prefix}22 vout1 n27 vin1 vin1 ${pmos} ${mir}
${prefix}23 n27 n26 vin1 vin1 ${pmos} ${mir}
${prefix}24 n26 n26 vin1 vin1 ${pmos} ${mir}
${prefix}25 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}26 n19 n19 vin1 vin1 ${pmos} ${mir}
${prefix}27 n18 n19 vin1 vin1 ${pmos} ${mir}
${prefix}28 n14 vb6 vin1 vin1 ${pmos} ${mir}
${prefix}29 n27 n14 vss vss ${nmos} ${width}
${prefix}30 n26 n29 vss vss ${nmos} ${width}
${prefix}31 n22 vb7 vss vss ${nmos} ${width}
${prefix}32 n19 vb8 n22 vss ${nmos} ${width}
${prefix}33 n23 n18 n22 vss ${nmos} ${width}
${prefix}34 n18 n29 vss vss ${nmos} ${width}
${prefix}35 n14 n14 vss vss ${nmos} ${width}
${prefix}36 n14 n29 vss vss ${nmos} ${width}
C37 vout1 n28 1p
C38 vout1 n29 1p
C39 n29 n18 1p
R40 n28 vss 10k
R41 vout1 n28 10k
.ends sky_at_2504
