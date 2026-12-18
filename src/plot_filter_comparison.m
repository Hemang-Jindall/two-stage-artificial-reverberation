function plot_filter_comparison(out,fs)
figure('Name','Four-method attenuation magnitude comparison');
for k=1:4
    subplot(2,2,k);
    semilogx(out(k).f,out(k).targetDb,'k--','LineWidth',1.5); hold on;
    semilogx(out(k).f,out(k).magDb,'LineWidth',1.3);
    grid on; xlim([1 fs/2]); ylim([-35 3]);
    xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');
    title(out(k).name); legend('Target','Obtained','Location','best');
end
figure('Name','Four-method estimated T60 comparison');
for k=1:4
    subplot(2,2,k);
    semilogx(out(k).f,out(k).targetT60,'k--','LineWidth',1.5); hold on;
    y=out(k).t60; y(~isfinite(y) | y>12 | y<0)=NaN;
    semilogx(out(k).f,y,'LineWidth',1.3);
    grid on; xlim([1 fs/2]); ylim([0 12]);
    xlabel('Frequency (Hz)'); ylabel('T_{60} (s)');
    title(out(k).name); legend('Target','Estimated','Location','best');
end
end
