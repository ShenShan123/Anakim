* Adapted from Analog Circuits SKY130. analogtobi_2974, core. See docs/blocks.md.
.subckt blk_at_2974 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n7 vss n13 vss ${nmos} ${width}
${prefix}3 n8 n12 n13 vss ${nmos} ${width}
${prefix}4 n13 n9 vss vss ${nmos} ${width}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 vb1 n14 vss vss ${nmos} ${width}
${prefix}11 n14 n14 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n14 n10 vdd vdd ${pmos} ${mir}
R15 n10 vss 10k
${prefix}16 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}18 n11 vclk2 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
.ends blk_at_2974
