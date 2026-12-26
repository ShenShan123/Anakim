* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2468 vb1 vb2 vb3 vb4 vb5 vb6 vb7 vin1 vout1 vref1 vss
${prefix}1 n13 n11 vin1 vin1 ${pmos} ${mir}
${prefix}2 n12 n11 vin1 vin1 ${pmos} ${mir}
${prefix}3 n31 vb1 n13 vin1 ${pmos} ${mir}
${prefix}4 n11 vb1 n12 vin1 ${pmos} ${mir}
${prefix}5 n16 vref1 n17 n24 ${pmos} ${mir}
${prefix}6 n19 n30 n17 n24 ${pmos} ${mir}
${prefix}7 n17 vb2 vin1 vin1 ${pmos} ${mir}
${prefix}8 n25 n16 vss vss ${nmos} ${width}
${prefix}9 n26 n19 vss vss ${nmos} ${width}
${prefix}10 n27 n16 vss vss ${nmos} ${width}
${prefix}11 n23 n19 vss vss ${nmos} ${width}
${prefix}12 n31 n14 n25 vss ${nmos} ${width}
${prefix}13 n11 n14 n26 vss ${nmos} ${width}
${prefix}14 n16 n14 n27 vss ${nmos} ${width}
${prefix}15 n19 n14 n23 vss ${nmos} ${width}
${prefix}16 n32 n14 vss vss ${nmos} ${width}
${prefix}17 n14 n14 n32 vss ${nmos} ${width}
${prefix}18 n14 n15 vin1 vin1 ${pmos} ${mir}
${prefix}19 n15 vb4 vb3 vss ${nmos} ${width}
${prefix}20 vb4 vb3 vss vss ${nmos} ${width}
${prefix}21 vb3 n18 vss vss ${nmos} ${width}
${prefix}22 n18 n18 vss vss ${nmos} ${width}
${prefix}23 n15 n15 vin1 vin1 ${pmos} ${mir}
${prefix}24 vb4 n15 vin1 vin1 ${pmos} ${mir}
${prefix}25 n18 n15 vin1 vin1 ${pmos} ${mir}
${prefix}26 vout1 n29 vin1 vin1 ${pmos} ${mir}
${prefix}27 n29 n28 vin1 vin1 ${pmos} ${mir}
${prefix}28 n28 n28 vin1 vin1 ${pmos} ${mir}
${prefix}29 n23 n23 vin1 vin1 ${pmos} ${mir}
${prefix}30 n21 n21 vin1 vin1 ${pmos} ${mir}
${prefix}31 n20 n21 vin1 vin1 ${pmos} ${mir}
${prefix}32 n16 vb5 vin1 vin1 ${pmos} ${mir}
${prefix}33 n29 n16 vss vss ${nmos} ${width}
${prefix}34 n28 n31 vss vss ${nmos} ${width}
${prefix}35 n22 vb6 vss vss ${nmos} ${width}
${prefix}36 n21 vb7 n22 vss ${nmos} ${width}
${prefix}37 n23 n20 n22 vss ${nmos} ${width}
${prefix}38 n20 n31 vss vss ${nmos} ${width}
${prefix}39 n16 n16 vss vss ${nmos} ${width}
${prefix}40 n16 n31 vss vss ${nmos} ${width}
C41 vout1 n30 1p
C42 vout1 n31 1p
C43 n31 n20 1p
R44 n30 vss 10k
R45 vout1 n30 10k
.ends sky_at_2468
