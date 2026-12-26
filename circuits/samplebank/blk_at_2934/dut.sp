* Adapted from Analog Circuits SKY130. analogtobi_2934, core. See docs/blocks.md.
.subckt blk_at_2934 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 n6 vss n12 vss ${nmos} ${width}
${prefix}3 n7 n11 n12 vss ${nmos} ${width}
${prefix}4 n12 n8 vss vss ${nmos} ${width}
${prefix}5 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n6 vdd vdd ${pmos} ${mir}
C8 vout1 n6 1p
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vdd vdd ${pmos} ${mir}
R11 n9 vss 10k
${prefix}12 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}14 n10 vclk2 n11 vss ${nmos} ${width}
C15 n11 vout1 1p
C16 n10 vss 1p
.ends blk_at_2934
