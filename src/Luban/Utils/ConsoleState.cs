using System.Runtime.InteropServices;

namespace Luban.Utils;

/// <summary>
/// [EsyLuban] 记下控制台窗口原来的输出代码页与输入模式，退出时写回。
///
/// 这两项属于整个窗口，不随进程结束还原。Luban 启动时把输出改成 UTF-8，并关闭快速编辑。
/// 在已经打开的窗口里运行过 Luban 之后，后面的程序仍按 UTF-8 显示，中文 Windows 上可能是乱码，
/// 鼠标也不能再选中文字。
/// </summary>
public sealed class ConsoleState
{
    private const int StdInputHandle = -10;

    private readonly uint _outputCodePage;
    private readonly uint? _inputMode;

    private ConsoleState(uint outputCodePage, uint? inputMode)
    {
        _outputCodePage = outputCodePage;
        _inputMode = inputMode;
    }

    /// <summary>在改动控制台之前调用。没有控制台时代码页为 0，输入不来自控制台时没有输入模式，退出时都不写回。</summary>
    public static ConsoleState Capture()
    {
        if (!OperatingSystem.IsWindows())
        {
            return new ConsoleState(0, null);
        }
        return new ConsoleState(GetConsoleOutputCP(), GetConsoleMode(GetStdHandle(StdInputHandle), out uint mode) ? mode : null);
    }

    /// <summary>
    /// 在日志配置好之后调用。ProcessExit 按登记的先后执行，NLog 登记在前，
    /// 所以还没有写出的日志会先按 UTF-8 写完，再改回代码页。
    /// </summary>
    public void RestoreOnExit()
    {
        // 出错时用 Environment.Exit 退出，不回到 Main，所以不写在 Main 的结尾。
        AppDomain.CurrentDomain.ProcessExit += (_, _) => Restore();
        // 按 Ctrl+C 结束时不触发 ProcessExit，用 -w 监视目录时只能这样结束。
        Console.CancelKeyPress += (_, _) => Restore();
    }

    private void Restore()
    {
        if (_outputCodePage != 0)
        {
            SetConsoleOutputCP(_outputCodePage);
        }
        if (_inputMode is { } mode)
        {
            SetConsoleMode(GetStdHandle(StdInputHandle), mode);
        }
    }

    [DllImport("kernel32.dll")]
    private static extern uint GetConsoleOutputCP();

    [DllImport("kernel32.dll")]
    private static extern bool SetConsoleOutputCP(uint codePage);

    [DllImport("kernel32.dll")]
    private static extern IntPtr GetStdHandle(int which);

    [DllImport("kernel32.dll")]
    private static extern bool GetConsoleMode(IntPtr handle, out uint mode);

    [DllImport("kernel32.dll")]
    private static extern bool SetConsoleMode(IntPtr handle, uint mode);
}
