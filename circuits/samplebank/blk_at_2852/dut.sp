* Adapted from Analog Circuits SKY130. analogtobi_2852, core. See docs/blocks.md.
.subckt blk_at_2852 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n9 n10 n11 vss ${nmos} ${width}
${prefix}3 n11 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n12 n13 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n14 vdd ${pmos} ${mir}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vss vss ${nmos} ${width}
${prefix}10 n16 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n16 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
R14 vdd n8 10k
${prefix}15 n15 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n8 vss vss ${nmos} ${width}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 n8 n15 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}20 n9 vclk2 n10 vss ${nmos} ${width}
C21 n10 vout1 1p
C22 n9 vss 1p
.ends blk_at_2852
