* Adapted from Analog Circuits SKY130. analogtobi_2628, core. See docs/blocks.md.
.subckt blk_at_2628 vb1 vb2 vb3 vb4 vdd vout1 vref1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n15 n16 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n13 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n16 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n8 n9 vdd vdd ${pmos} ${mir}
R14 n9 vss 10k
${prefix}15 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n15 vout1 vdd ${pmos} ${mir}
${prefix}17 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb4 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 n11 vb2 n14 vss ${nmos} ${width}
R21 n13 vss 10k
R22 vout1 n13 10k
C23 n15 vss 1p
C24 n11 vout1 1p
.ends blk_at_2628
