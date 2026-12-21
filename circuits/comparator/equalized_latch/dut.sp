.subckt regenerator op om clk vss
${prefix}1 op om vss vss ${nmos} ${width}
${prefix}2 om op vss vss ${nmos} ${width}
${prefix}3 op clk vss vss ${nmos} ${width} M=2
${prefix}4 om clk vss vss ${nmos} ${width} M=2
${prefix}5 op clk om vss ${nmos} ${width}
.ends regenerator

.subckt equalized_latch ip im rst op om vdd vss
Rt vdd bias 'rtk*1k'
${prefix}1 tail rst bias vdd ${pmos} ${width} M=4
${prefix}2 om ip tail vdd ${pmos} ${width} M=2
${prefix}3 op im tail vdd ${pmos} ${width} M=2
Xregen op om rst vss regenerator
Rp op vss 'rlk*1k'
Rm om vss 'rlk*1k'
Cp op vss 'cff*1f'
Cm om vss 'cff*1f'
.ends equalized_latch
