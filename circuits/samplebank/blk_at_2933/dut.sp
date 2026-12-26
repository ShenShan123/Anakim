* Adapted from Analog Circuits SKY130. analogtobi_2933, core. See docs/blocks.md.
.subckt blk_at_2933 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n8 vss n14 vss ${nmos} ${width}
${prefix}3 n9 n13 n14 vss ${nmos} ${width}
${prefix}4 n14 n10 vss vss ${nmos} ${width}
${prefix}5 n8 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n8 vdd vdd ${pmos} ${mir}
C8 vout1 n8 1p
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n11 vb1 vss vss ${nmos} ${width}
${prefix}12 n7 vb1 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}14 vb1 n11 vdd vdd ${pmos} ${mir}
R15 vb1 n7 10k
${prefix}16 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}17 n12 vclk2 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
.ends blk_at_2933
