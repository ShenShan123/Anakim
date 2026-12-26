* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0888 ib1 vdd vin1 vin2 vout1 vss
${prefix}1 n12 n11 n6 vdd ${pmos} ${mir}
${prefix}2 n11 n11 n14 vdd ${pmos} ${mir}
${prefix}3 n6 n14 vdd vdd ${pmos} ${mir}
${prefix}4 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n28 n28 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n28 vdd vdd ${pmos} ${mir}
${prefix}7 n24 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n27 n32 n24 vdd ${pmos} ${mir}
${prefix}9 n22 n13 n24 vdd ${pmos} ${mir}
${prefix}10 n20 n31 n18 vdd ${pmos} ${mir}
${prefix}11 n16 n13 n18 vdd ${pmos} ${mir}
${prefix}12 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n25 n25 vdd vdd ${pmos} ${mir}
${prefix}14 n34 n25 vdd vdd ${pmos} ${mir}
${prefix}15 n21 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}17 n33 n21 n30 vdd ${pmos} ${mir}
${prefix}18 n29 n14 vdd vdd ${pmos} ${mir}
${prefix}19 vout1 n34 n35 vdd ${pmos} ${mir}
${prefix}20 n30 n30 vdd vdd ${pmos} ${mir}
${prefix}21 n35 n30 vdd vdd ${pmos} ${mir}
${prefix}22 n32 vin2 n29 vdd ${pmos} ${mir}
${prefix}23 n31 vin1 n29 vdd ${pmos} ${mir}
${prefix}24 n13 n12 vss vss ${nmos} ${width}
${prefix}25 n7 n23 vss vss ${nmos} ${width}
${prefix}26 n8 n23 vss vss ${nmos} ${width}
${prefix}27 n23 n23 vss vss ${nmos} ${width}
${prefix}28 n12 n12 n13 vss ${nmos} ${width}
${prefix}29 n11 ib1 n7 vss ${nmos} ${width}
${prefix}30 n28 ib1 n8 vss ${nmos} ${width}
${prefix}31 ib1 ib1 n23 vss ${nmos} ${width}
${prefix}32 n22 n22 vss vss ${nmos} ${width}
${prefix}33 n27 n22 vss vss ${nmos} ${width}
${prefix}34 n16 n16 vss vss ${nmos} ${width}
${prefix}35 n20 n16 vss vss ${nmos} ${width}
${prefix}36 n25 n15 n26 n9 ${nmos} ${width}
${prefix}37 n34 n35 n26 n9 ${nmos} ${width}
${prefix}38 n26 n23 vss vss ${nmos} ${width}
${prefix}39 n19 n23 vss vss ${nmos} ${width}
${prefix}40 n21 n30 n19 n10 ${nmos} ${width}
${prefix}41 n17 n15 n19 n10 ${nmos} ${width}
${prefix}42 n32 n23 vss vss ${nmos} ${width}
${prefix}43 n31 n23 vss vss ${nmos} ${width}
${prefix}44 vout1 n27 n32 vss ${nmos} ${width}
${prefix}45 n33 n20 n31 vss ${nmos} ${width}
C46 n27 vss 1p
C47 n20 vss 1p
C48 vdd n34 1p
C49 vdd n21 1p
C50 vout1 vss 1p
.ends sky_at_0888
