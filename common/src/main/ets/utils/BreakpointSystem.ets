import { mediaquery } from '@kit.ArkUI';
import { commonConstants } from '../constants/CommonConstants';
/**
 * 断点类型枚举
 */
export enum BreakpointType {
  SM = 'sm',
  MD = 'md',
  LG = 'lg',
  XL = 'xl'
}

/**
 * 断点类型选项接口
 * 用于定义不同断点下的值
 */
declare interface BreakpointValueOption<T> extends Record<string, T | undefined> {
  sm?: T;
  md?: T;
  lg?: T;
  xl?: T;
}

/**
 * 断点类型类
 * 根据当前断点获取对应的值
 */
export class BreakpointValue<T> {
  options: BreakpointValueOption<T>;

  constructor(option: BreakpointValueOption<T>) {
    this.options = option;
  }

  getValue(currentBreakPoint: string): T {
    return this.options[currentBreakPoint] as T;
  }
}

/**
 * 断点配置类
 */
class Breakpoint {
  name: string = '';
  size: number = 0;
  mediaQueryListener?: mediaquery.MediaQueryListener;
}

/**
 * 断点系统类
 * 负责注册/注销媒体查询监听，管理当前断点状态
 */
export class BreakpointSystem {
  private currentBreakpoint: string = commonConstants.breakpointsInitializeName;
  private breakpointId: string = commonConstants.breakpointIdInitializeName;
  private readonly breakpoints: Breakpoint[] = [
    { name: commonConstants.breakpointsSmName, size: commonConstants.breakpointsSmSize },
    { name: commonConstants.breakpointsMdName, size: commonConstants.breakpointsMdSize },
    { name: commonConstants.breakpointsLgName, size: commonConstants.breakpointsLgSize },
    { name: commonConstants.breakpointsXlName, size: commonConstants.breakpointsXlSize }
  ];

  constructor(breakpointId?: string) {
    if (breakpointId) {
      this.breakpointId = breakpointId;
    }
  }

  /**
   * 注册断点监听
   * @param uiContext UI上下文
   */
  public register(uiContext: UIContext): void {
    this.breakpoints.forEach((breakpoint: Breakpoint, index: number) => {
      let condition: string = '';
      if (index === this.breakpoints.length - 1) {
        // 最后一个断点：宽度 >= 断点值
        condition = `(${breakpoint.size}vp<=width)`;
      } else {
        // 其他断点：断点值 <= 宽度 < 下一个断点值
        condition = `(${breakpoint.size}vp<=width<${this.breakpoints[index + 1].size}vp)`;
      }

      breakpoint.mediaQueryListener = uiContext.getMediaQuery().matchMediaSync(condition);
      breakpoint.mediaQueryListener.on('change', (mediaQueryResult: mediaquery.MediaQueryResult) => {
        if (mediaQueryResult.matches) {
          this.updateCurrentBreakpoint(breakpoint.name);
        }
      });
    });
  }

  /**
   * 注销断点监听
   */
  public unregister(): void {
    this.breakpoints.forEach((breakpoint: Breakpoint) => {
      breakpoint.mediaQueryListener?.off('change');
    });
  }

  /**
   * 更新当前断点
   * @param breakpoint 新的断点值
   */
  private updateCurrentBreakpoint(breakpoint: string): void {
    if (this.currentBreakpoint !== breakpoint) {
      this.currentBreakpoint = breakpoint;
      AppStorage.setOrCreate<string>(this.breakpointId, this.currentBreakpoint);
      // 同时更新是否为平板的标识
      const isTablet = breakpoint === commonConstants.breakpointsLgName ||
        breakpoint === commonConstants.breakpointsXlName;
      AppStorage.setOrCreate<boolean>('isTablet', isTablet);
    }
  }

  /**
   * 获取当前断点
   */
  public getCurrentBreakpoint(): string {
    return this.currentBreakpoint;
  }

  /**
   * 判断是否为平板设备
   */
  public isTablet(): boolean {
    return this.currentBreakpoint === commonConstants.breakpointsLgName ||
      this.currentBreakpoint === commonConstants.breakpointsXlName;
  }

  /**
   * 判断是否为手机设备
   */
  public isPhone(): boolean {
    return this.currentBreakpoint === commonConstants.breakpointsSmName ||
      this.currentBreakpoint === commonConstants.breakpointsMdName;
  }
}

/**
 * 全局断点系统实例
 */
export const breakpointSystem = new BreakpointSystem();