* Adapted from Analog Circuits SKY130. analogtobi_0983, core. See docs/blocks.md.
.subckt blk_at_0983 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}2 vss n15 n16 vdd ${pmos} ${mir}
${prefix}3 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n11 n9 vdd ${pmos} ${mir}
${prefix}6 n15 n11 n8 vdd ${pmos} ${mir}
${prefix}7 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vout1 vb1 vss vss ${nmos} ${width}
${prefix}11 n12 vb1 vss vss ${nmos} ${width}
${prefix}12 n6 vin2 n12 vss ${nmos} ${width}
${prefix}13 n14 vin2 n12 vss ${nmos} ${width}
${prefix}14 n14 vin1 n12 vss ${nmos} ${width}
${prefix}15 n7 vin1 n12 vss ${nmos} ${width}
${prefix}16 n11 n13 n7 vss ${nmos} ${width}
${prefix}17 n13 n13 n12 vss ${nmos} ${width}
${prefix}18 n15 n13 n6 vss ${nmos} ${width}
R19 n10 n11 10k
C20 n15 vout1 1p
.ends blk_at_0983
