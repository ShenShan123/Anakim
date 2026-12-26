* Adapted from Analog Circuits SKY130. analogtobi_0661, core. See docs/blocks.md.
.subckt blk_at_0661 ib1 ib2 vdd vin1 vout1 vss
${prefix}1 vdd ib2 n6 vss ${nmos} ${width}
${prefix}2 ib2 n7 vss vss ${nmos} ${width}
${prefix}3 n8 n8 vss vss ${nmos} ${width}
${prefix}4 n7 n8 vss vss ${nmos} ${width}
${prefix}5 n8 vout1 ib1 vdd ${pmos} ${mir}
${prefix}6 n7 vin1 ib1 vdd ${pmos} ${mir}
R7 n6 vout1 10k
C8 vout1 vss 1p
.ends blk_at_0661
