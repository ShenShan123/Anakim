* Adapted from Analog Circuits SKY130. analogtobi_3428, core. See docs/blocks.md.
.subckt blk_at_3428 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 n8 n11 ${pmos} ${mir}
${prefix}2 n9 vss n8 n11 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n9 n10 n12 vss ${nmos} ${width}
${prefix}6 n13 n9 vss vss ${nmos} ${width}
${prefix}7 n12 n9 vss vss ${nmos} ${width}
${prefix}8 n6 n7 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
R10 vdd n7 10k
${prefix}11 n17 n7 vss vss ${nmos} ${width}
${prefix}12 n7 n7 vss vss ${nmos} ${width}
${prefix}13 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n17 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}16 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}17 n15 vclk1 vss vss ${nmos} ${width}
${prefix}18 n14 vclk2 vss vss ${nmos} ${width}
C19 n16 vout1 1p
C20 n15 n14 1p
.ends blk_at_3428
